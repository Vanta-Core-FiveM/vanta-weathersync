local Translations = {
    weather = {
        now_frozen = 'El clima ahora está congelado.',
        now_unfrozen = 'El clima ya no está congelado.',
        invalid_syntax = 'Sintaxis inválida, la sintaxis correcta es: /weather <tipo_de_clima>',
        invalid_syntaxc = 'Sintaxis inválida, usa /weather <tipo_de_clima>.',
        updated = 'El clima ha sido actualizado.',
        invalid = 'Tipo de clima inválido.',
        invalidc = 'Tipo de clima inválido.',
        willchangeto = 'El clima cambiará a: %{value}.',
        accessdenied = 'Acceso denegado para el comando /weather.',
    },
    dynamic_weather = {
        disabled = 'Los cambios dinámicos del clima están desactivados.',
        enabled = 'Los cambios dinámicos del clima están activados.',
    },
    time = {
        frozenc = 'El tiempo ahora está congelado.',
        unfrozenc = 'El tiempo ya no está congelado.',
        now_frozen = 'El tiempo ahora está congelado.',
        now_unfrozen = 'El tiempo ya no está congelado.',
        morning = 'Hora establecida a la mañana.',
        noon = 'Hora establecida al mediodía.',
        evening = 'Hora establecida a la tarde.',
        night = 'Hora establecida a la noche.',
        change = 'La hora ha cambiado a %{value}:%{value2}.',
        changec = 'La hora fue cambiada a: %{value}!',
        invalid = 'Sintaxis inválida, la sintaxis correcta es: time <hora> <minuto>!',
        invalidc = 'Sintaxis inválida. Usa /time <hora> <minuto>.',
        access = 'Acceso denegado para el comando /time.',
    },
    blackout = {
        enabled = 'El apagón está activado.',
        enabledc = 'El apagón está activado.',
        disabled = 'El apagón está desactivado.',
        disabledc = 'El apagón está desactivado.',
        vehicle_enabled = 'El apagón de vehículos está activado.',
        vehicle_disabled = 'El apagón de vehículos está desactivado.',
    },
    menu = {
        accessdenied = 'Acceso no autorizado.',
    },
    help = {
        weathercommand = 'Cambiar el clima.',
        weathertype = 'tipo_de_clima',
        availableweather = 'Tipos disponibles: CLEAR EXTRASUNNY CLOUDS OVERCAST RAIN CLEARING THUNDER SMOG FOGGY XMAS SNOW SNOWLIGHT BLIZZARD NEUTRAL',
        timecommand = 'Cambiar la hora.',
        timehname = 'horas',
        timemname = 'minutos',
        timeh = 'Un número entre 0 - 23',
        timem = 'Un número entre 0 - 59',
        freezecommand = 'Congelar / descongelar el tiempo.',
        freezeweathercommand = 'Activar/desactivar cambios dinámicos del clima.',
        morningcommand = 'Establecer la hora a las 09:00',
        nooncommand = 'Establecer la hora a las 12:00',
        eveningcommand = 'Establecer la hora a las 18:00',
        nightcommand = 'Establecer la hora a las 23:00',
        blackoutcommand = 'Alternar modo apagón.',
    },
}

if GetConvar('vanta_locale', GetConvar('qb_locale', 'en')) == 'es' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
