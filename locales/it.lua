local Translations = {
    weather = {
        now_frozen = 'Il meteo è ora bloccato.',
        now_unfrozen = 'Il meteo non è più bloccato.',
        invalid_syntax = 'Sintassi non valida, la sintassi corretta è: /weather <tipo_meteo>',
        invalid_syntaxc = 'Sintassi non valida, usa /weather <tipo_meteo>.',
        updated = 'Il meteo è stato aggiornato.',
        invalid = 'Tipo di meteo non valido.',
        invalidc = 'Tipo di meteo non valido.',
        willchangeto = 'Il meteo cambierà in: %{value}.',
        accessdenied = 'Accesso negato per il comando /weather.',
    },
    dynamic_weather = {
        disabled = 'I cambiamenti meteo dinamici sono ora disattivati.',
        enabled = 'I cambiamenti meteo dinamici sono ora attivati.',
    },
    time = {
        frozenc = 'Il tempo è ora bloccato.',
        unfrozenc = 'Il tempo non è più bloccato.',
        now_frozen = 'Il tempo è ora bloccato.',
        now_unfrozen = 'Il tempo non è più bloccato.',
        morning = 'Orario impostato alla mattina.',
        noon = 'Orario impostato a mezzogiorno.',
        evening = 'Orario impostato alla sera.',
        night = 'Orario impostato alla notte.',
        change = 'L\'orario è cambiato a %{value}:%{value2}.',
        changec = 'L\'orario è stato cambiato a: %{value}!',
        invalid = 'Sintassi non valida, la sintassi corretta è: time <ora> <minuto>!',
        invalidc = 'Sintassi non valida. Usa /time <ora> <minuto>.',
        access = 'Accesso negato per il comando /time.',
    },
    blackout = {
        enabled = 'Il blackout è ora attivato.',
        enabledc = 'Il blackout è ora attivato.',
        disabled = 'Il blackout è ora disattivato.',
        disabledc = 'Il blackout è ora disattivato.',
        vehicle_enabled = 'Il blackout dei veicoli è ora attivato.',
        vehicle_disabled = 'Il blackout dei veicoli è ora disattivato.',
    },
    menu = {
        accessdenied = 'Accesso non autorizzato.',
    },
    help = {
        weathercommand = 'Cambia il meteo.',
        weathertype = 'tipo_meteo',
        availableweather = 'Tipi disponibili: CLEAR EXTRASUNNY CLOUDS OVERCAST RAIN CLEARING THUNDER SMOG FOGGY XMAS SNOW SNOWLIGHT BLIZZARD NEUTRAL',
        timecommand = 'Cambia l\'orario.',
        timehname = 'ore',
        timemname = 'minuti',
        timeh = 'Un numero tra 0 - 23',
        timem = 'Un numero tra 0 - 59',
        freezecommand = 'Blocca / sblocca il tempo.',
        freezeweathercommand = 'Attiva/disattiva i cambiamenti meteo dinamici.',
        morningcommand = 'Imposta l\'orario alle 09:00',
        nooncommand = 'Imposta l\'orario alle 12:00',
        eveningcommand = 'Imposta l\'orario alle 18:00',
        nightcommand = 'Imposta l\'orario alle 23:00',
        blackoutcommand = 'Attiva/disattiva la modalità blackout.',
    },
}

if GetConvar('vanta_locale', GetConvar('qb_locale', 'en')) == 'it' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
