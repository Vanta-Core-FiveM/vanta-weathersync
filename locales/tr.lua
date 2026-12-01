local Translations = {
    weather = {
        now_frozen = 'Hava durumu artık donduruldu.',
        now_unfrozen = 'Hava durumu artık dondurulmamış.',
        invalid_syntax = 'Geçersiz sözdizimi, doğru sözdizimi: /weather <hava_türü>',
        invalid_syntaxc = 'Geçersiz sözdizimi, /weather <hava_türü> kullanın.',
        updated = 'Hava durumu güncellendi.',
        invalid = 'Geçersiz hava türü.',
        invalidc = 'Geçersiz hava türü.',
        willchangeto = 'Hava durumu şuna değişecek: %{value}.',
        accessdenied = '/weather komutu için erişim reddedildi.',
    },
    dynamic_weather = {
        disabled = 'Dinamik hava değişiklikleri artık devre dışı.',
        enabled = 'Dinamik hava değişiklikleri artık etkin.',
    },
    time = {
        frozenc = 'Zaman artık donduruldu.',
        unfrozenc = 'Zaman artık dondurulmamış.',
        now_frozen = 'Zaman artık donduruldu.',
        now_unfrozen = 'Zaman artık dondurulmamış.',
        morning = 'Zaman sabaha ayarlandı.',
        noon = 'Zaman öğlene ayarlandı.',
        evening = 'Zaman akşama ayarlandı.',
        night = 'Zaman geceye ayarlandı.',
        change = 'Zaman %{value}:%{value2} olarak değiştirildi.',
        changec = 'Zaman şuna değiştirildi: %{value}!',
        invalid = 'Geçersiz sözdizimi, doğru sözdizimi: time <saat> <dakika>!',
        invalidc = 'Geçersiz sözdizimi. /time <saat> <dakika> kullanın.',
        access = '/time komutu için erişim reddedildi.',
    },
    blackout = {
        enabled = 'Elektrik kesintisi artık etkin.',
        enabledc = 'Elektrik kesintisi artık etkin.',
        disabled = 'Elektrik kesintisi artık devre dışı.',
        disabledc = 'Elektrik kesintisi artık devre dışı.',
        vehicle_enabled = 'Araç elektrik kesintisi artık etkin.',
        vehicle_disabled = 'Araç elektrik kesintisi artık devre dışı.',
    },
    menu = {
        accessdenied = 'Yetkiniz yok.',
    },
    help = {
        weathercommand = 'Hava durumunu değiştir.',
        weathertype = 'hava_türü',
        availableweather = 'Mevcut türler: CLEAR EXTRASUNNY CLOUDS OVERCAST RAIN CLEARING THUNDER SMOG FOGGY XMAS SNOW SNOWLIGHT BLIZZARD NEUTRAL',
        timecommand = 'Zamanı değiştir.',
        timehname = 'saat',
        timemname = 'dakika',
        timeh = '0 - 23 arası bir sayı',
        timem = '0 - 59 arası bir sayı',
        freezecommand = 'Zamanı dondur / çöz.',
        freezeweathercommand = 'Dinamik hava değişikliklerini etkinleştir/devre dışı bırak.',
        morningcommand = 'Zamanı 09:00 olarak ayarla',
        nooncommand = 'Zamanı 12:00 olarak ayarla',
        eveningcommand = 'Zamanı 18:00 olarak ayarla',
        nightcommand = 'Zamanı 23:00 olarak ayarla',
        blackoutcommand = 'Elektrik kesintisi modunu değiştir.',
    },
}

if GetConvar('vanta_locale', GetConvar('qb_locale', 'en')) == 'tr' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
