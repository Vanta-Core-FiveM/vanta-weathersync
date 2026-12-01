local Translations = {
    weather = {
        now_frozen = '天気が固定されました。',
        now_unfrozen = '天気の固定が解除されました。',
        invalid_syntax = '無効な構文です。正しい構文: /weather <天気タイプ>',
        invalid_syntaxc = '無効な構文です。/weather <天気タイプ> を使用してください。',
        updated = '天気が更新されました。',
        invalid = '無効な天気タイプです。',
        invalidc = '無効な天気タイプです。',
        willchangeto = '天気が変更されます: %{value}。',
        accessdenied = '/weather コマンドへのアクセスが拒否されました。',
    },
    dynamic_weather = {
        disabled = '動的天気変化が無効になりました。',
        enabled = '動的天気変化が有効になりました。',
    },
    time = {
        frozenc = '時間が固定されました。',
        unfrozenc = '時間の固定が解除されました。',
        now_frozen = '時間が固定されました。',
        now_unfrozen = '時間の固定が解除されました。',
        morning = '時間を朝に設定しました。',
        noon = '時間を正午に設定しました。',
        evening = '時間を夕方に設定しました。',
        night = '時間を夜に設定しました。',
        change = '時間が %{value}:%{value2} に変更されました。',
        changec = '時間が変更されました: %{value}!',
        invalid = '無効な構文です。正しい構文: time <時> <分>!',
        invalidc = '無効な構文です。/time <時> <分> を使用してください。',
        access = '/time コマンドへのアクセスが拒否されました。',
    },
    blackout = {
        enabled = '停電が有効になりました。',
        enabledc = '停電が有効になりました。',
        disabled = '停電が無効になりました。',
        disabledc = '停電が無効になりました。',
        vehicle_enabled = '車両停電が有効になりました。',
        vehicle_disabled = '車両停電が無効になりました。',
    },
    menu = {
        accessdenied = '権限がありません。',
    },
    help = {
        weathercommand = '天気を変更する。',
        weathertype = '天気タイプ',
        availableweather = '利用可能なタイプ: CLEAR EXTRASUNNY CLOUDS OVERCAST RAIN CLEARING THUNDER SMOG FOGGY XMAS SNOW SNOWLIGHT BLIZZARD NEUTRAL',
        timecommand = '時間を変更する。',
        timehname = '時間',
        timemname = '分',
        timeh = '0 - 23 の数字',
        timem = '0 - 59 の数字',
        freezecommand = '時間を固定 / 解除する。',
        freezeweathercommand = '動的天気変化を有効/無効にする。',
        morningcommand = '時間を 09:00 に設定する',
        nooncommand = '時間を 12:00 に設定する',
        eveningcommand = '時間を 18:00 に設定する',
        nightcommand = '時間を 23:00 に設定する',
        blackoutcommand = '停電モードを切り替える。',
    },
}

if GetConvar('vanta_locale', GetConvar('qb_locale', 'en')) == 'ja' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
