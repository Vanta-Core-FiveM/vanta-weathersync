local Translations = {
    weather = {
        now_frozen = 'Pogoda jest teraz zamrożona.',
        now_unfrozen = 'Pogoda nie jest już zamrożona.',
        invalid_syntax = 'Nieprawidłowa składnia, poprawna składnia to: /weather <typ_pogody>',
        invalid_syntaxc = 'Nieprawidłowa składnia, użyj /weather <typ_pogody>.',
        updated = 'Pogoda została zaktualizowana.',
        invalid = 'Nieprawidłowy typ pogody.',
        invalidc = 'Nieprawidłowy typ pogody.',
        willchangeto = 'Pogoda zmieni się na: %{value}.',
        accessdenied = 'Odmowa dostępu do komendy /weather.',
    },
    dynamic_weather = {
        disabled = 'Dynamiczne zmiany pogody są teraz wyłączone.',
        enabled = 'Dynamiczne zmiany pogody są teraz włączone.',
    },
    time = {
        frozenc = 'Czas jest teraz zamrożony.',
        unfrozenc = 'Czas nie jest już zamrożony.',
        now_frozen = 'Czas jest teraz zamrożony.',
        now_unfrozen = 'Czas nie jest już zamrożony.',
        morning = 'Czas ustawiony na rano.',
        noon = 'Czas ustawiony na południe.',
        evening = 'Czas ustawiony na wieczór.',
        night = 'Czas ustawiony na noc.',
        change = 'Czas został zmieniony na %{value}:%{value2}.',
        changec = 'Czas został zmieniony na: %{value}!',
        invalid = 'Nieprawidłowa składnia, poprawna składnia to: time <godzina> <minuta>!',
        invalidc = 'Nieprawidłowa składnia. Użyj /time <godzina> <minuta>.',
        access = 'Odmowa dostępu do komendy /time.',
    },
    blackout = {
        enabled = 'Zaciemnienie jest teraz włączone.',
        enabledc = 'Zaciemnienie jest teraz włączone.',
        disabled = 'Zaciemnienie jest teraz wyłączone.',
        disabledc = 'Zaciemnienie jest teraz wyłączone.',
        vehicle_enabled = 'Zaciemnienie pojazdów jest teraz włączone.',
        vehicle_disabled = 'Zaciemnienie pojazdów jest teraz wyłączone.',
    },
    menu = {
        accessdenied = 'Brak uprawnień.',
    },
    help = {
        weathercommand = 'Zmień pogodę.',
        weathertype = 'typ_pogody',
        availableweather = 'Dostępne typy: CLEAR EXTRASUNNY CLOUDS OVERCAST RAIN CLEARING THUNDER SMOG FOGGY XMAS SNOW SNOWLIGHT BLIZZARD NEUTRAL',
        timecommand = 'Zmień czas.',
        timehname = 'godziny',
        timemname = 'minuty',
        timeh = 'Liczba między 0 - 23',
        timem = 'Liczba między 0 - 59',
        freezecommand = 'Zamroź / odmroź czas.',
        freezeweathercommand = 'Włącz/wyłącz dynamiczne zmiany pogody.',
        morningcommand = 'Ustaw czas na 09:00',
        nooncommand = 'Ustaw czas na 12:00',
        eveningcommand = 'Ustaw czas na 18:00',
        nightcommand = 'Ustaw czas na 23:00',
        blackoutcommand = 'Przełącz tryb zaciemnienia.',
    },
}

if GetConvar('vanta_locale', GetConvar('qb_locale', 'en')) == 'pl' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
