local Translations = {
    weather = {
        now_frozen = 'La météo est maintenant figée.',
        now_unfrozen = 'La météo n\'est plus figée.',
        invalid_syntax = 'Syntaxe invalide, la syntaxe correcte est : /weather <type_de_météo>',
        invalid_syntaxc = 'Syntaxe invalide, utilisez /weather <type_de_météo>.',
        updated = 'La météo a été mise à jour.',
        invalid = 'Type de météo invalide.',
        invalidc = 'Type de météo invalide.',
        willchangeto = 'La météo changera pour : %{value}.',
        accessdenied = 'Accès refusé pour la commande /weather.',
    },
    dynamic_weather = {
        disabled = 'Les changements météo dynamiques sont désactivés.',
        enabled = 'Les changements météo dynamiques sont activés.',
    },
    time = {
        frozenc = 'Le temps est maintenant figé.',
        unfrozenc = 'Le temps n\'est plus figé.',
        now_frozen = 'Le temps est maintenant figé.',
        now_unfrozen = 'Le temps n\'est plus figé.',
        morning = 'Heure réglée au matin.',
        noon = 'Heure réglée à midi.',
        evening = 'Heure réglée au soir.',
        night = 'Heure réglée à la nuit.',
        change = 'L\'heure a changé à %{value}:%{value2}.',
        changec = 'L\'heure a été changée à : %{value} !',
        invalid = 'Syntaxe invalide, la syntaxe correcte est : time <heure> <minute> !',
        invalidc = 'Syntaxe invalide. Utilisez /time <heure> <minute>.',
        access = 'Accès refusé pour la commande /time.',
    },
    blackout = {
        enabled = 'La panne de courant est activée.',
        enabledc = 'La panne de courant est activée.',
        disabled = 'La panne de courant est désactivée.',
        disabledc = 'La panne de courant est désactivée.',
        vehicle_enabled = 'La panne de courant des véhicules est activée.',
        vehicle_disabled = 'La panne de courant des véhicules est désactivée.',
    },
    menu = {
        accessdenied = 'Accès non autorisé.',
    },
    help = {
        weathercommand = 'Changer la météo.',
        weathertype = 'type_de_météo',
        availableweather = 'Types disponibles : CLEAR EXTRASUNNY CLOUDS OVERCAST RAIN CLEARING THUNDER SMOG FOGGY XMAS SNOW SNOWLIGHT BLIZZARD NEUTRAL',
        timecommand = 'Changer l\'heure.',
        timehname = 'heures',
        timemname = 'minutes',
        timeh = 'Un nombre entre 0 - 23',
        timem = 'Un nombre entre 0 - 59',
        freezecommand = 'Figer / débloquer le temps.',
        freezeweathercommand = 'Activer/désactiver les changements météo dynamiques.',
        morningcommand = 'Régler l\'heure à 09:00',
        nooncommand = 'Régler l\'heure à 12:00',
        eveningcommand = 'Régler l\'heure à 18:00',
        nightcommand = 'Régler l\'heure à 23:00',
        blackoutcommand = 'Basculer le mode panne de courant.',
    },
}

if GetConvar('vanta_locale', GetConvar('qb_locale', 'en')) == 'fr' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
