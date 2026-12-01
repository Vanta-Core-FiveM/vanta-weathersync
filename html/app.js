// vanta-weathersync admin menu (/envmenu). The server sends the state; every button asks the server, which
// checks the player is an admin, makes the change and answers with the new state.
(() => {
    const IN_GAME = typeof GetParentResourceName === 'function';
    const $ = (sel) => document.querySelector(sel);
    const esc = (t) => String(t ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));

    const ICONS = {
        sun: '<circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/>',
        cloud: '<path d="M17.5 19H7a5 5 0 1 1 1.6-9.7A6 6 0 0 1 20 11.5 3.75 3.75 0 0 1 17.5 19Z"/>',
        cloudsun: '<path d="M12 2v2M4.9 4.9l1.4 1.4M2 12h2M19.1 4.9l-1.4 1.4"/><path d="M15.9 9.6A4 4 0 0 0 8 12"/><path d="M16 21H8.5a4 4 0 1 1 1.3-7.8A5 5 0 0 1 19 15.2 3 3 0 0 1 16 21Z"/>',
        rain: '<path d="M16 14H7a5 5 0 1 1 1.6-9.7A6 6 0 0 1 20 6.5 3.75 3.75 0 0 1 16 14Z"/><path d="M8 18l-1 3M12 18l-1 3M16 18l-1 3"/>',
        storm: '<path d="M16 13H7a5 5 0 1 1 1.6-9.7A6 6 0 0 1 20 5.5 3.75 3.75 0 0 1 16 13Z"/><path d="m13 13-3 5h4l-3 5"/>',
        fog: '<path d="M4 9h16M3 13h18M5 17h14M8 21h8"/><path d="M7 5h10"/>',
        snow: '<path d="M12 2v20M4.9 7l14.2 10M4.9 17 19.1 7"/><path d="m9 4 3 3 3-3M9 20l3-3 3 3"/>',
        moon: '<path d="M20 14.5A8.5 8.5 0 1 1 9.5 4a7 7 0 0 0 10.5 10.5Z"/>',
        sunrise: '<path d="M12 2v6M5 10l1.4 1.4M19 10l-1.4 1.4M2 18h20M7 18a5 5 0 0 1 10 0"/><path d="m8 6 4-4 4 4"/>',
        sunset: '<path d="M12 9V3M5 10l1.4 1.4M19 10l-1.4 1.4M2 18h20M7 18a5 5 0 0 1 10 0"/><path d="m8 6 4 4 4-4"/>',
        clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
        pause: '<circle cx="12" cy="12" r="9"/><path d="M10 9v6M14 9v6"/>',
        shuffle: '<path d="M2 18h4l9-12h7"/><path d="M2 6h4l3 4M13 14l2 4h7"/><path d="m19 3 3 3-3 3M19 15l3 3-3 3"/>',
        bulb: '<path d="M9 18h6M10 22h4"/><path d="M12 2a7 7 0 0 0-4 12.7V16h8v-1.3A7 7 0 0 0 12 2Z"/>',
        car: '<path d="M5 17h14M6 17v2M18 17v2"/><path d="M3 13l2-6h14l2 6v4H3Z"/><circle cx="7.5" cy="14" r="1"/><circle cx="16.5" cy="14" r="1"/>',
        x: '<path d="M18 6 6 18M6 6l12 12"/>',
        check: '<path d="M20 6 9 17l-5-5"/>',
    };
    const icon = (name) => `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${ICONS[name] || ''}</svg>`;

    const WEATHER = {
        EXTRASUNNY: ['Sunny', 'sun'], CLEAR: ['Clear', 'sun'], NEUTRAL: ['Mild', 'cloudsun'], CLOUDS: ['Cloudy', 'cloudsun'],
        OVERCAST: ['Overcast', 'cloud'], CLEARING: ['Clearing', 'cloudsun'], RAIN: ['Rain', 'rain'], THUNDER: ['Thunder', 'storm'],
        SMOG: ['Smog', 'fog'], FOGGY: ['Foggy', 'fog'], SNOWLIGHT: ['Light snow', 'snow'], SNOW: ['Snow', 'snow'],
        BLIZZARD: ['Blizzard', 'snow'], XMAS: ['Christmas', 'snow'], HALLOWEEN: ['Halloween', 'moon'],
    };
    const weatherName = (w) => (WEATHER[w] || [w])[0];
    const weatherIcon = (w) => (WEATHER[w] || [, 'cloud'])[1];
    const PRESETS = [['Morning', 9, 'sunrise'], ['Noon', 12, 'sun'], ['Evening', 18, 'sunset'], ['Night', 23, 'moon']];
    const pad = (n) => String(n).padStart(2, '0');

    let state = null;
    let busy = false;

    function post(name, data) {
        if (!IN_GAME) return Promise.resolve(window.EnvPreview ? window.EnvPreview(name, data) : {});
        return fetch(`https://${GetParentResourceName()}/${name}`, { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(data || {}) })
            .then((r) => r.json()).catch(() => ({}));
    }

    function act(action, value) {
        if (busy) return;
        busy = true;
        post('action', { action, value }).then((next) => {
            busy = false;
            if (next && next.weather) { state = next; render(); }
        });
    }

    function sw(id, iconName, title, sub, on, disabled) {
        return `<button type="button" class="env__switch${on ? ' is-on' : ''}" data-toggle="${id}"${disabled ? ' disabled' : ''}>
            ${icon(iconName)}<span><strong>${esc(title)}</strong><small>${esc(sub)}</small></span><i class="env__toggle"></i></button>`;
    }

    function render() {
        const s = state;
        if (!s) return;
        const temp = s.temperature != null ? ` · <b>${esc(s.temperature)}°${esc(s.unit)}</b>` : '';
        const going = s.target ? ` → ${esc(s.target)}` : '';
        $('#envBody').innerHTML = `
            <header class="env__head">
                <span class="env__icon">${icon(weatherIcon(s.weather))}</span>
                <div class="env__now">
                    <small>Environment</small>
                    <div class="env__clock">${pad(s.hour)}:${pad(s.minute)}${going}</div>
                    <div class="env__cond"><b>${esc(weatherName(s.weather))}</b>${temp}${s.freeze ? ' · time frozen' : ''}${s.blackout ? ' · blackout' : ''}</div>
                </div>
                <button type="button" class="env__close" data-close title="Close">${icon('x')}</button>
            </header>

            <section class="env__section">
                <h3>Time ${s.realTime ? '<small>Following the real clock</small>' : '<small>Changes glide over a few seconds</small>'}</h3>
                <div class="env__presets">
                    ${PRESETS.map(([label, hour, ic]) => `<button type="button" class="env__preset" data-hour="${hour}"${s.realTime ? ' disabled' : ''}>${icon(ic)}<span>${label}</span><small>${pad(hour)}:00</small></button>`).join('')}
                </div>
                <form class="env__custom" data-form="time">
                    <input class="v-input" name="hour" inputmode="numeric" maxlength="2" placeholder="HH" value="${pad(s.hour)}" autocomplete="off"${s.realTime ? ' disabled' : ''}>
                    <b>:</b>
                    <input class="v-input" name="minute" inputmode="numeric" maxlength="2" placeholder="MM" value="${pad(s.minute)}" autocomplete="off"${s.realTime ? ' disabled' : ''}>
                    <button type="submit" class="v-btn v-btn--primary"${s.realTime ? ' disabled' : ''}>Set time</button>
                </form>
            </section>

            <section class="env__section">
                <h3>Weather ${s.dynamic && s.nextChange ? `<small>Changes on its own in ${esc(s.nextChange)} min</small>` : ''}</h3>
                <div class="env__weather">
                    ${(s.weathers || []).map((w) => `<button type="button" class="env__tile${w === s.weather ? ' is-active' : ''}" data-weather="${esc(w)}">${icon(weatherIcon(w))}${esc(weatherName(w))}</button>`).join('')}
                </div>
            </section>

            <section class="env__section">
                <div class="env__switches">
                    ${sw('freeze', 'pause', 'Freeze time', s.freeze ? 'The clock is stopped' : 'The clock is running', s.freeze, s.realTime)}
                    ${sw('dynamic', 'shuffle', 'Dynamic weather', s.dynamic ? 'Weather changes on its own' : 'Weather stays as set', s.dynamic)}
                    ${sw('blackout', 'bulb', 'Blackout', s.blackout ? 'Street and building lights are off' : 'Lights are on', s.blackout)}
                    ${sw('blackoutVehicle', 'car', 'Vehicle lights in blackout', s.blackoutVehicle ? 'Vehicle lights go out too' : 'Vehicle lights still work', s.blackoutVehicle, !s.blackout)}
                </div>
            </section>`;
    }

    document.addEventListener('click', (e) => {
        const el = e.target.closest('button');
        if (!el || el.disabled) return;
        if (el.matches('[data-close]')) return close();
        if (el.dataset.hour) return act('time', { hour: Number(el.dataset.hour), minute: 0 });
        if (el.dataset.weather) return act('weather', el.dataset.weather);
        if (el.dataset.toggle) return act(el.dataset.toggle);
    });

    document.addEventListener('submit', (e) => {
        if (!e.target.matches('[data-form="time"]')) return;
        e.preventDefault();
        const f = e.target;
        const hour = Number(f.hour.value.replace(/\D/g, ''));
        const minute = Number(f.minute.value.replace(/\D/g, '') || 0);
        if (f.hour.value === '' || hour > 23 || minute > 59) return f.hour.focus();
        act('time', { hour, minute });
    });

    function open(next) {
        state = next;
        render();
        $('#env').classList.remove('is-hidden');
    }

    function close() {
        $('#env').classList.add('is-hidden');
        post('close');
    }

    window.addEventListener('keydown', (e) => {
        if (e.key === 'Escape' && !$('#env').classList.contains('is-hidden')) close();
    });

    window.addEventListener('message', (e) => {
        const d = e.data || {};
        if (d.action === 'open') open(d.state);
        else if (d.action === 'state' && d.state && d.state.weather) {
            // don't redraw under someone typing a time
            const typing = document.activeElement && document.activeElement.matches('.env__custom input');
            state = d.state;
            if (!typing) render();
        }
    });

    if (IN_GAME) {
        post('vantaAccent').then((d) => { if (d && /^#[0-9a-f]{3,8}$/i.test(d.accent || '')) document.documentElement.style.setProperty('--v-accent', d.accent); });
    }

    // ══ browser preview: sample state ════════════════════════════════════════
    if (!IN_GAME) {
        document.body.style.background = 'linear-gradient(180deg, #4b5563, #111827)';
        const sample = {
            weather: 'CLOUDS', blackout: false, blackoutVehicle: false, dynamic: true, freeze: false, hour: 14, minute: 37,
            temperature: 71, unit: 'F', realTime: false, nextChange: 18,
            weathers: ['EXTRASUNNY', 'CLEAR', 'NEUTRAL', 'CLOUDS', 'OVERCAST', 'CLEARING', 'RAIN', 'THUNDER', 'SMOG', 'FOGGY', 'SNOWLIGHT', 'SNOW', 'BLIZZARD', 'XMAS'],
        };
        window.EnvPreview = (name, data) => {
            if (name !== 'action') return {};
            const s = sample;
            if (data.action === 'weather') s.weather = data.value;
            else if (data.action === 'time') { s.target = `${pad(data.value.hour)}:${pad(data.value.minute)}`; }
            else if (data.action in s) s[data.action] = !s[data.action];
            if (!s.blackout) s.blackoutVehicle = false;
            return JSON.parse(JSON.stringify(s));
        };
        open(JSON.parse(JSON.stringify(sample)));
    }
})();
