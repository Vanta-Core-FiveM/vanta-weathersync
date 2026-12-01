local Translations = {
    weather = {
        now_frozen = 'Het weer is nu bevroren.',
        now_unfrozen = 'Het weer is niet meer bevroren.',
        invalid_syntax = 'Ongeldige syntax, de juiste syntax is: /weather <weertype>',
        invalid_syntaxc = 'Ongeldige syntax, gebruik /weather <weertype>.',
        updated = 'Het weer is bijgewerkt.',
        invalid = 'Ongeldig weertype.',
        invalidc = 'Ongeldig weertype.',
        willchangeto = 'Het weer zal veranderen naar: %{value}.',
        accessdenied = 'Toegang geweigerd voor het commando /weather.',
    },
    dynamic_weather = {
        disabled = 'Dynamische weersveranderingen zijn nu uitgeschakeld.',
        enabled = 'Dynamische weersveranderingen zijn nu ingeschakeld.',
    },
    time = {
        frozenc = 'De tijd is nu bevroren.',
        unfrozenc = 'De tijd is niet meer bevroren.',
        now_frozen = 'De tijd is nu bevroren.',
        now_unfrozen = 'De tijd is niet meer bevroren.',
        morning = 'Tijd ingesteld op ochtend.',
        noon = 'Tijd ingesteld op middag.',
        evening = 'Tijd ingesteld op avond.',
        night = 'Tijd ingesteld op nacht.',
        change = 'De tijd is veranderd naar %{value}:%{value2}.',
        changec = 'De tijd is veranderd naar: %{value}!',
        invalid = 'Ongeldige syntax, de juiste syntax is: time <uur> <minuut>!',
        invalidc = 'Ongeldige syntax. Gebruik /time <uur> <minuut>.',
        access = 'Toegang geweigerd voor het commando /time.',
    },
    blackout = {
        enabled = 'Stroomuitval is nu ingeschakeld.',
        enabledc = 'Stroomuitval is nu ingeschakeld.',
        disabled = 'Stroomuitval is nu uitgeschakeld.',
        disabledc = 'Stroomuitval is nu uitgeschakeld.',
        vehicle_enabled = 'Voertuig stroomuitval is nu ingeschakeld.',
        vehicle_disabled = 'Voertuig stroomuitval is nu uitgeschakeld.',
    },
    menu = {
        accessdenied = 'Geen toegang.',
    },
    help = {
        weathercommand = 'Verander het weer.',
        weathertype = 'weertype',
        availableweather = 'Beschikbare types: CLEAR EXTRASUNNY CLOUDS OVERCAST RAIN CLEARING THUNDER SMOG FOGGY XMAS SNOW SNOWLIGHT BLIZZARD NEUTRAL',
        timecommand = 'Verander de tijd.',
        timehname = 'uren',
        timemname = 'minuten',
        timeh = 'Een getal tussen 0 - 23',
        timem = 'Een getal tussen 0 - 59',
        freezecommand = 'Tijd bevriezen / ontdooien.',
        freezeweathercommand = 'Dynamische weersveranderingen in-/uitschakelen.',
        morningcommand = 'De tijd instellen op 09:00',
        nooncommand = 'De tijd instellen op 12:00',
        eveningcommand = 'De tijd instellen op 18:00',
        nightcommand = 'De tijd instellen op 23:00',
        blackoutcommand = 'Stroomuitval modus wisselen.',
    },
}

if GetConvar('vanta_locale', GetConvar('qb_locale', 'en')) == 'nl' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
