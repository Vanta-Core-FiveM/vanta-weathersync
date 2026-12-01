local Translations = {
    weather = {
        now_frozen = 'O clima está agora congelado.',
        now_unfrozen = 'O clima já não está congelado.',
        invalid_syntax = 'Sintaxe inválida, a sintaxe correta é: /weather <tipo_de_clima>',
        invalid_syntaxc = 'Sintaxe inválida, use /weather <tipo_de_clima>.',
        updated = 'O clima foi atualizado.',
        invalid = 'Tipo de clima inválido.',
        invalidc = 'Tipo de clima inválido.',
        willchangeto = 'O clima mudará para: %{value}.',
        accessdenied = 'Acesso negado para o comando /weather.',
    },
    dynamic_weather = {
        disabled = 'As mudanças dinâmicas de clima estão desativadas.',
        enabled = 'As mudanças dinâmicas de clima estão ativadas.',
    },
    time = {
        frozenc = 'O tempo está agora congelado.',
        unfrozenc = 'O tempo já não está congelado.',
        now_frozen = 'O tempo está agora congelado.',
        now_unfrozen = 'O tempo já não está congelado.',
        morning = 'Horário definido para manhã.',
        noon = 'Horário definido para meio-dia.',
        evening = 'Horário definido para tarde.',
        night = 'Horário definido para noite.',
        change = 'O horário mudou para %{value}:%{value2}.',
        changec = 'O horário foi alterado para: %{value}!',
        invalid = 'Sintaxe inválida, a sintaxe correta é: time <hora> <minuto>!',
        invalidc = 'Sintaxe inválida. Use /time <hora> <minuto>.',
        access = 'Acesso negado para o comando /time.',
    },
    blackout = {
        enabled = 'O apagão está ativado.',
        enabledc = 'O apagão está ativado.',
        disabled = 'O apagão está desativado.',
        disabledc = 'O apagão está desativado.',
        vehicle_enabled = 'O apagão de veículos está ativado.',
        vehicle_disabled = 'O apagão de veículos está desativado.',
    },
    menu = {
        accessdenied = 'Acesso não autorizado.',
    },
    help = {
        weathercommand = 'Alterar o clima.',
        weathertype = 'tipo_de_clima',
        availableweather = 'Tipos disponíveis: CLEAR EXTRASUNNY CLOUDS OVERCAST RAIN CLEARING THUNDER SMOG FOGGY XMAS SNOW SNOWLIGHT BLIZZARD NEUTRAL',
        timecommand = 'Alterar o horário.',
        timehname = 'horas',
        timemname = 'minutos',
        timeh = 'Um número entre 0 - 23',
        timem = 'Um número entre 0 - 59',
        freezecommand = 'Congelar / descongelar o tempo.',
        freezeweathercommand = 'Ativar/desativar mudanças dinâmicas de clima.',
        morningcommand = 'Definir o horário para 09:00',
        nooncommand = 'Definir o horário para 12:00',
        eveningcommand = 'Definir o horário para 18:00',
        nightcommand = 'Definir o horário para 23:00',
        blackoutcommand = 'Alternar modo apagão.',
    },
}

if GetConvar('vanta_locale', GetConvar('qb_locale', 'en')) == 'pt' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
