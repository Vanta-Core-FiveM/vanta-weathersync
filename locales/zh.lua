local Translations = {
    weather = {
        now_frozen = '天气已冻结。',
        now_unfrozen = '天气已解冻。',
        invalid_syntax = '语法无效，正确语法为: /weather <天气类型>',
        invalid_syntaxc = '语法无效，请使用 /weather <天气类型>。',
        updated = '天气已更新。',
        invalid = '无效的天气类型。',
        invalidc = '无效的天气类型。',
        willchangeto = '天气将变为: %{value}。',
        accessdenied = '/weather 命令访问被拒绝。',
    },
    dynamic_weather = {
        disabled = '动态天气变化已禁用。',
        enabled = '动态天气变化已启用。',
    },
    time = {
        frozenc = '时间已冻结。',
        unfrozenc = '时间已解冻。',
        now_frozen = '时间已冻结。',
        now_unfrozen = '时间已解冻。',
        morning = '时间设置为早晨。',
        noon = '时间设置为中午。',
        evening = '时间设置为傍晚。',
        night = '时间设置为夜晚。',
        change = '时间已更改为 %{value}:%{value2}。',
        changec = '时间已更改为: %{value}!',
        invalid = '语法无效，正确语法为: time <小时> <分钟>！',
        invalidc = '语法无效。请使用 /time <小时> <分钟>。',
        access = '/time 命令访问被拒绝。',
    },
    blackout = {
        enabled = '停电模式已启用。',
        enabledc = '停电模式已启用。',
        disabled = '停电模式已禁用。',
        disabledc = '停电模式已禁用。',
        vehicle_enabled = '车辆停电已启用。',
        vehicle_disabled = '车辆停电已禁用。',
    },
    menu = {
        accessdenied = '未授权。',
    },
    help = {
        weathercommand = '更改天气。',
        weathertype = '天气类型',
        availableweather = '可用类型: CLEAR EXTRASUNNY CLOUDS OVERCAST RAIN CLEARING THUNDER SMOG FOGGY XMAS SNOW SNOWLIGHT BLIZZARD NEUTRAL',
        timecommand = '更改时间。',
        timehname = '小时',
        timemname = '分钟',
        timeh = '0 - 23 之间的数字',
        timem = '0 - 59 之间的数字',
        freezecommand = '冻结 / 解冻时间。',
        freezeweathercommand = '启用/禁用动态天气变化。',
        morningcommand = '将时间设置为 09:00',
        nooncommand = '将时间设置为 12:00',
        eveningcommand = '将时间设置为 18:00',
        nightcommand = '将时间设置为 23:00',
        blackoutcommand = '切换停电模式。',
    },
}

if GetConvar('vanta_locale', GetConvar('qb_locale', 'en')) == 'zh' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
