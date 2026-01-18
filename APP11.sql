-- INTERROGATION

-- 1) Afficher le nombre de capteurs par station (numéro de station)
SELECT 
    cpr_stt_id, COUNT(*)
FROM capteur_cpr
GROUP BY cpr_stt_id
ORDER BY cpr_stt_id ASC;

-- 2) Afficher le nombre de station par type de station (numéro du type), trié par ordre décroissant du nombre de stations.
SELECT stt_tst_id, COUNT (*)
FROM station_stt
GROUP BY stt_tst_id
ORDER BY COUNT (*) DESC;

-- 3) Afficher la plus ptite valeur, la plus grande valeur, ainsi que la valeur moyenne (arrondir à 2 décimales) des relevés de chaque polluant (numéro de polluant). Renommer les colonnes résultat de manière appropriée
SELECT 
    rlv_plt_id AS "Polluant_id", MIN(rlv_mesure) AS "Val_min", MAX(rlv_mesure) AS "Val_max", ROUND(AVG(rlv_mesure), 2) AS "Moy"
FROM releve_rlv
GROUP BY rlv_plt_id
ORDER BY rlv_plt_id;

-- 4) Même chose que précédemment, mais vous afficherez le nom du polluant à la place du numéro (on suppose que les nom de polluant sont uniques)
SELECT
    plt_nom AS "Polluant_id", MIN(rlv_mesure) AS "Val_min", MAX(rlv_mesure) AS "Val_max", ROUND(AVG(rlv_mesure), 2) AS "Moy"
FROM releve_rlv JOIN polluant_plt 
    ON (plt_id = rlv_plt_id)
GROUP BY plt_nom;

-- 5) Lister le nombre de capteurs par station pour les stations ayant au moins 2 capteurs. On affichera le numéro de la station et le nombre capteurs
SELECT 
    cpr_stt_id, COUNT(*)
FROM capteur_cpr
GROUP BY cpr_stt_id
HAVING COUNT(*) > 1;

-- 6) Donnez les valeurs des moyennes journalières relevées sur chacun des polluants des capteurs. Le résulta sera trié par date et par capteur. La valeur de la moyenne sera arrondie à 2 décimales
SELECT 
    rlv_plt_id, rlv_date, rlv_cpr_id, ROUND(AVG(rlv_mesure), 2) AS "Moy_Journalière"
FROM releve_rlv
GROUP BY rlv_plt_id, rlv_date, rlv_cpr_id
ORDER BY rlv_date, rlv_cpr_id;

-- 7) Lister les stations ayant le même type que la station numéro 4 (numéro de station, nom de station). Le type de la station 4 ne doit PAS apparaître directement dans votre requête.
SELECT 
    stt_id, stt_nom
FROM station_stt 
WHERE stt_tst_id = (SELECT stt_tst_id FROM station_stt WHERE stt_id = 4);


-- MODIFICATIONS

-- 1) Compléter la description du monoxyde de carbone. Le seuil est à 10, le commentaire est " mg/m3 - moyenne glissante sur 8h consécutives. "
UPDATE polluant_plt
SET plt_seuil_info = 10, plt_seuil_com = 'mg/m3 - moyenne glissante sur 8h consécutives.'
WHERE plt_nom = 'Monoxyde de carbone';

-- 2) Ajouter un nouveau polluant, avec les valeurs suivantes. Identifiant : 6, nom : Benzène, seuil : 5, commentaire seuil :  "moyenne annuelle".
INSERT INTO POLLUANT_PLT (PLT_ID, PLT_NOM, PLT_SEUIL_INFO, PLT_SEUIL_COM) VALUES (6,'Benzène',5.0,'moyenne annuelle');

-- 3) Ajouter la station suivante / Identifiant: 11, nom: Notre Dame de Gravenchon-Pasteur, date d'installation : 25 mai 2003, type: 4
INSERT INTO STATION_STT (STT_ID, STT_NOM, STT_DATE_INST, STT_TST_ID) 
VALUES (11.0, 'Notre Dame de Gravenchon-Pasteur', to_date('05/25/2003', 'MM/DD/YYYY'), 4.0);

-- 4) La législation a changé: les seuils dalerte d'information sont baissés de 10%. Modifier les données en conséquence
UPDATE polluant_plt
SET plt_seuil_info = plt_seuil_info*(1-1/10);

-- 5) Supprimer les mesures associées au polluant numéro 5
DELETE FROM releve_rlv
WHERE rlv_plt_id = 5;

--  INTERPRETATION

-- 1) Insérer la mesure suivante. Numéro : 217, date : date du jour, heure : 0, mesure : 8, capteur : 5, polluant : 1
INSERT INTO RELEVE_RLV (RLV_ID, RLV_DATE, RLV_HEURE, RLV_MESURE, RLV_CPR_ID, RLV_PLT_ID) 
VALUES (217, to_date('01/18/2026', 'MM/DD/YYYY'), 0.0, 8.0, 5.0, 1.0);

-- Commentaire: Il y a une erreur due a la contrainte "CONSTRAINT rlv_heure_ck CHECK (rlv_heure BETWEEN 1 AND 24)" qui impose que l'heure soit comprise entre 1 et 24

-- 2) Supprimer le type de station "Urbaine"
DELETE FROM type_station_tst
WHERE tst_nom = 'Urbaine';

-- Commentaire: Il y a une erreur due à la contrainte "CONSTRAINT stt_tst_id_fk FOREIGN KEY(stt_tst_id) REFERENCES type_station_tst(tst_id)" qui oblige qu'un type de station ne suisse être supprimé si il est utilisé dans une autre table

-- 3) Insérer le polluant suivant. Numéro : 1, nom : Arsenic. Pas de valeur pour le seuil et le commentaire associé
INSERT INTO POLLUANT_PLT (PLT_ID, PLT_NOM, PLT_SEUIL_COM) VALUES (1.0,'Arsenic','moyenne horaire');

-- Commentaire: Il y a une erreur due a la vialation de la contrainte "CONSTRAINT plt_pk PRIMARY KEY(plt_id)" qui impose que la clé primaire soit unique

-- 4) Insérer le capteur suivant. Pas de numéro, date du jour, station: 1.
INSERT INTO CAPTEUR_CPR (CPR_DATE_MES, CPR_STT_ID) VALUES (to_date('01/18/2026', 'MM/DD/YYYY'),1.0);

-- Commentaire: Il y a une erreur due a l'absence de la clé primaire qui est obligation pour l'insertion d'une nouvelle valeur

-- 5) Insérer le capteur suivant. Numéro: 14, date du jour, station: 15.
INSERT INTO CAPTEUR_CPR (CPR_ID, CPR_DATE_MES, CPR_STT_ID) VALUES (14.0,to_date('01/18/2026', 'MM/DD/YYYY'),15.0);

-- Commentaire: Il y a une erreur due a l'innexistance d'une station a l'identifaint 15

--  COMPLETER LE CODE

-- 1) Modifier le code  SQL de création de la table d'alertes. Cette table doit comporter 3 contraintes : une clé primaire, une clé étrangère avec suppression en cascade, une contrainte NOT NULL sur la colonne lrt_mesure
CREATE TABLE alerte_lrt (
    lrt_id NUMBER(10),
    lrt_plt_nom VARCHAR(40),
    lrt_mesure NUMBER(5,2) NOT NULL,
    lrt_ville VARCHAR(32),
    lrt_stt_id NUMBER(2),
    lrt_date_rel DATE,
    lrt_date_ale DATE,
    CONSTRAINT PK_lrt_id PRIMARY KEY(lrt_id),
    CONSTRAINT FK_lrt_stt_id FOREIGN KEY(lrt_stt_id) REFERENCES station_stt(stt_id) ON DELETE CASCADE
);

-- 2) En une seule instruction, insérer dans cette table les données d'alertes correspondant aux valeurs présentes dans la table releve_rlv
INSERT INTO alerte_lrt (
    lrt_id,
    lrt_plt_nom,
    lrt_mesure,
    lrt_ville,
    lrt_stt_id,
    lrt_date_rel,
    lrt_date_ale
)
SELECT
    r.rlv_id,
    p.plt_nom,
    r.rlv_mesure,
    s.stt_ville,
    s.stt_id,
    r.rlv_date,
    SYSDATE
FROM releve_rlv r
JOIN polluant_plt p ON p.plt_id = r.rlv_plt_id
JOIN capteur_cpr c ON c.cpr_id = r.rlv_cpr_id
JOIN station_stt s ON s.stt_id = c.cpr_stt_id
WHERE rlv_mesure IS NOT NULL AND rlv_mesure > plt_seuil_info ;

SELECT * FROM alerte_lrt;
--  REQUETE AVANCEES

-- 1) Donnez le nombre de valeur manquantes dans les mesures par capteur et par jour
SELECT COUNT(*)
FROM releve_rlv
WHERE rlv_mesure IS NULL
GROUP BY rlv_cpr_id, rlv_date;

-- 2) Lister les polluants pour lesquels il n'y a aucune mesure
SELECT *
FROM polluant_plt
WHERE NOT EXISTS (
    SELECT 1
    FROM releve_rlv 
    WHERE rlv_plt_id = plt_id
      AND rlv_mesure IS NOT NULL
);

-- 3) Lister les capteurs ayant une date de mise en service postérieure à la date d'installation de leur station
SELECT * 
FROM capteur_cpr INNER JOIN station_stt
    ON (stt_id = cpr_stt_id)
WHERE stt_date_inst < cpr_date_mes;

-- 4) Lister les capteurs qui captent à la fois le polluant 4 et le polluant 2
SELECT *
FROM capteur_cpr
WHERE 4 IN (SELECT cpt_plt_id
            FROM capte_cpt
            WHERE cpt_cpr_id = cpr_id) AND
    2 IN (SELECT cpt_plt_id
            FROM capte_cpt
            WHERE cpt_cpr_id = cpr_id);