local Translations = {
    weather = {
        now_frozen = 'Das Wetter ist jetzt eingefroren.',
        now_unfrozen = 'Das Wetter ist nicht mehr eingefroren.',
        invalid_syntax = 'Ungültige Syntax, korrekte Syntax ist: /weather <Wettertyp>',
        invalid_syntaxc = 'Ungültige Syntax, benutze /weather <Wettertyp>.',
        updated = 'Das Wetter wurde aktualisiert.',
        invalid = 'Ungültiger Wettertyp.',
        invalidc = 'Ungültiger Wettertyp.',
        willchangeto = 'Das Wetter wird sich ändern zu: %{value}.',
        accessdenied = 'Zugriff für den Befehl /weather verweigert.',
    },
    dynamic_weather = {
        disabled = 'Dynamische Wetteränderungen sind jetzt deaktiviert.',
        enabled = 'Dynamische Wetteränderungen sind jetzt aktiviert.',
    },
    time = {
        frozenc = 'Die Zeit ist jetzt eingefroren.',
        unfrozenc = 'Die Zeit ist nicht mehr eingefroren.',
        now_frozen = 'Die Zeit ist jetzt eingefroren.',
        now_unfrozen = 'Die Zeit ist nicht mehr eingefroren.',
        morning = 'Zeit auf Morgen gesetzt.',
        noon = 'Zeit auf Mittag gesetzt.',
        evening = 'Zeit auf Abend gesetzt.',
        night = 'Zeit auf Nacht gesetzt.',
        change = 'Die Zeit wurde geändert auf %{value}:%{value2}.',
        changec = 'Die Zeit wurde geändert auf: %{value}!',
        invalid = 'Ungültige Syntax, korrekte Syntax ist: time <Stunde> <Minute>!',
        invalidc = 'Ungültige Syntax. Benutze /time <Stunde> <Minute>.',
        access = 'Zugriff für den Befehl /time verweigert.',
    },
    blackout = {
        enabled = 'Stromausfall ist jetzt aktiviert.',
        enabledc = 'Stromausfall ist jetzt aktiviert.',
        disabled = 'Stromausfall ist jetzt deaktiviert.',
        disabledc = 'Stromausfall ist jetzt deaktiviert.',
        vehicle_enabled = 'Fahrzeug-Stromausfall ist jetzt aktiviert.',
        vehicle_disabled = 'Fahrzeug-Stromausfall ist jetzt deaktiviert.',
    },
    menu = {
        accessdenied = 'Keine Berechtigung.',
    },
    help = {
        weathercommand = 'Das Wetter ändern.',
        weathertype = 'Wettertyp',
        availableweather = 'Verfügbare Typen: CLEAR EXTRASUNNY CLOUDS OVERCAST RAIN CLEARING THUNDER SMOG FOGGY XMAS SNOW SNOWLIGHT BLIZZARD NEUTRAL',
        timecommand = 'Die Zeit ändern.',
        timehname = 'Stunden',
        timemname = 'Minuten',
        timeh = 'Eine Zahl zwischen 0 - 23',
        timem = 'Eine Zahl zwischen 0 - 59',
        freezecommand = 'Zeit einfrieren / auftauen.',
        freezeweathercommand = 'Dynamische Wetteränderungen aktivieren/deaktivieren.',
        morningcommand = 'Die Zeit auf 09:00 setzen',
        nooncommand = 'Die Zeit auf 12:00 setzen',
        eveningcommand = 'Die Zeit auf 18:00 setzen',
        nightcommand = 'Die Zeit auf 23:00 setzen',
        blackoutcommand = 'Stromausfall-Modus umschalten.',
    },
}

if GetConvar('vanta_locale', GetConvar('qb_locale', 'en')) == 'de' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
