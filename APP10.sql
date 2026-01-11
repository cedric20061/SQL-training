-- 1) Afficher les types de station (toutes les données).
SELECT * FROM type_station_tst;

-- 2) Afficher les stations (identifiant, nom, ville).
SELECT
    stt_id, stt_nom, stt_ville
FROM station_stt;

-- 3) Afficher les villes comportant des stations (sans doublon).
SELECT DISTINCT
    stt_ville
FROM station_stt;

-- 4) Afficher les polluants (toutes les données) par ordre alphabétique des noms.
SELECT *
FROM polluant_plt
ORDER BY plt_nom ASC;

-- 5) Afficher les stations de la plus ancienne à la plus récente (toutes les données).
SELECT *
FROM station_stt
ORDER BY stt_date_inst DESC;

-- 6) Lister l’ensemble des capteurs (toutes les données) de la station 9 et de la station 10.
SELECT *
FROM capteur_cpr
WHERE cpr_stt_id IN (9,10);

-- 7) Lister les stations (toutes les données) installées entre 2000 et 2010.
SELECT *
FROM station_stt
WHERE stt_date_inst BETWEEN DATE '2000-01-01' AND DATE '2010-12-31';

-- 8) Lister les polluants (toutes les données) pour lesquels on ne connait pas le seuil.
SELECT *
FROM polluant_plt
WHERE plt_seuil_info IS NULL;

-- 9) Lister les polluants (identifiant et nom) ayant le mot oxyde dans leur nom. Le résultat sera trié par ordre alphabétique inverse.
SELECT 
    plt_id,
    plt_nom
FROM polluant_plt
WHERE plt_nom LIKE '%oxyde%'
ORDER BY plt_nom DESC;

-- 10) Compter le nombre de stations situées à Rouen.
SELECT COUNT(*)
FROM station_stt
WHERE stt_ville = 'Rouen';

-- 11) Lister toutes les informations des stations et des types de station qui correspondent.
SELECT *
FROM station_stt INNER JOIN type_station_tst 
    ON (tst_id = stt_tst_id);

-- 12) Pour l’ensemble des relevés du capteur 5, afficher les données du relevé et le nom du polluant avec son seuil cible.
SELECT 
    releve_rlv.*,
    plt_nom,
    plt_seuil_info
FROM releve_rlv JOIN polluant_plt 
    ON rlv_plt_id = plt_id
WHERE rlv_cpr_id = 5;

-- 13) Lister les capteurs (identifiant et date) avec le nom et la ville de leur station.
SELECT 
    cpr_id, cpr_date_mes, stt_nom, stt_ville
FROM capteur_cpr JOIN station_stt
    ON stt_id = cpr_stt_id;

-- 14) Lister les capteurs dont la mise en service a lieu après l’installation de la station. Vous afficherez l’identifiant et la date de mise en service ainsi que le nom de la station.
SELECT 
    cpr_id, cpr_date_mes, stt_nom
FROM capteur_cpr JOIN station_stt
    ON stt_id = cpr_stt_id
WHERE cpr_date_mes > stt_date_inst;

-- 15) Lister les polluants (nom du polluant) pour lesquels il manque une ou plusieurs valeurs dans le relevé.
SELECT
    plt_nom
FROM polluant_plt JOIN releve_rlv
    ON rlv_plt_id = plt_id
WHERE rlv_date IS NULL OR rlv_heure IS NULL OR rlv_mesure IS NULL OR rlv_cpr_id IS NULL;

-- 16) Donner la valeur moyenne de la concentration de dioxyde de soufre sur l’ensemble des relevés. De préférence, arrondissez à 2 décimales.
SELECT ROUND(AVG(rlv_mesure), 2)
FROM releve_rlv JOIN polluant_plt 
    ON rlv_plt_id = plt_id
WHERE plt_nom = 'Dioxyde de soufre';

-- 17) Lister l’ensemble des mesures (date, heure, valeur mesurée, identifiant du polluant) réalisées par la station d’Evreux.
SELECT
    rlv_date, rlv_heure, rlv_mesure, rlv_plt_id
FROM releve_rlv JOIN capteur_cpr
    ON cpr_id = rlv_cpr_id
    JOIN station_stt
        ON stt_id = cpr_stt_id
    WHERE stt_ville = 'Evreux';
    
-- 18) Compter le nombre de mesures relevées à Rouen.
SELECT COUNT(*)
FROM releve_rlv JOIN capteur_cpr
    ON cpr_id = rlv_cpr_id
    JOIN station_stt
        ON stt_id = cpr_stt_id
    WHERE stt_ville = 'Rouen';
    
-- 19) L’unité de mesure est le microgramme par m3. Afficher les valeurs relevées pour le polluant numéro 5 en milligrammes par m3, ainsi que la date de la mesure.
SELECT 
    rlv_mesure/1000 AS "rlv_mesure/1000", rlv_date
FROM releve_rlv JOIN polluant_plt
    ON plt_id = rlv_plt_id
WHERE plt_id = 5;

-- 20) Lister les relevés (toutes les données) du 15 décembre 2015 avant midi.
SELECT *
FROM releve_rlv
WHERE rlv_date = DATE '2015-12-15' AND rlv_heure < 12;

-- 21) Donner le nom de la ville, la date et l’heure pour laquelle le seuil d’ozone a été dépassé.
SELECT 
    stt_ville, rlv_date, rlv_heure
FROM releve_rlv JOIN polluant_plt
    ON plt_id = rlv_plt_id
    JOIN capteur_cpr
        ON cpr_id = rlv_cpr_id
        JOIN station_stt
            ON stt_id = cpr_stt_id
WHERE plt_nom = 'Ozone' AND rlv_mesure > plt_seuil_info;