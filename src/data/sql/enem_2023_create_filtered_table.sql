-- Editing current table
ALTER TABLE enem_2023
ADD COLUMN municipio_escola STRING;
UPDATE enem_2023
SET municipio_escola = COALESCE(NO_MUNICIPIO_ESC, NO_MUNICIPIO_PROVA);

ALTER TABLE enem_2023
ADD COLUMN cod_municipio_escola STRING;
UPDATE enem_2023
SET cod_municipio_escola = COALESCE(CO_MUNICIPIO_ESC, CO_MUNICIPIO_PROVA);

ALTER TABLE enem_2023
ADD COLUMN uf_escola STRING;
UPDATE enem_2023
SET uf_escola = COALESCE(SG_UF_ESC, SG_UF_PROVA);

-- Creating filtered table
CREATE TABLE enem_2023_filtered AS
SELECT
  NO_MUNICIPIO_ESC AS municipio_escola_original,
  municipio_escola,
  NO_MUNICIPIO_PROVA AS municipio_prova,
  cod_municipio_escola,
  uf_escola,
  TP_FAIXA_ETARIA AS faixa_etaria,
  TP_SEXO AS sexo,
  CASE
    WHEN TP_COR_RACA = 0 THEN 'nao_informado'
    WHEN TP_COR_RACA = 1 THEN 'branca'
    WHEN TP_COR_RACA = 2 THEN 'preta'
    WHEN TP_COR_RACA = 3 THEN 'parda'
    WHEN TP_COR_RACA = 4 THEN 'amarela'
    WHEN TP_COR_RACA = 5 THEN 'indigena'
    WHEN TP_COR_RACA = 6 THEN 'nao_dispoe_informacao'
    ELSE 'desconhecido'
  END AS cor_raca,
  TP_ESCOLA AS tipo_escola,
  NU_NOTA_CN AS nota_cn,
  NU_NOTA_CH AS nota_ch,
  NU_NOTA_LC AS nota_lc,
  NU_NOTA_MT AS nota_mt,
  NU_NOTA_REDACAO AS nota_redacao,
  ROUND((NU_NOTA_CN + NU_NOTA_CH + NU_NOTA_LC + NU_NOTA_MT + NU_NOTA_REDACAO) / 5,3) AS media_provas,
  TP_STATUS_REDACAO AS status_redacao,
  Q005 AS qtd_pessoas_moram_residencia,
  CASE Q001
        WHEN 'A' THEN 'Nunca estudou'
        WHEN 'B' THEN 'Fundamental incompleto'
        WHEN 'C' THEN 'Fundamental incompleto'
        WHEN 'D' THEN 'Fundamental completo - EM incompleto'
        WHEN 'E' THEN 'Ensino médio completo - Ensino superior incompleto'
        WHEN 'F' THEN 'Superior completo'
        WHEN 'G' THEN 'Pos graduacao'
        WHEN 'H' THEN 'Nao sabe'
        ELSE Q001
    END AS serie_estudou_pai,
    CASE Q002
        WHEN 'A' THEN 'Nunca estudou'
        WHEN 'B' THEN 'Fundamental incompleto'
        WHEN 'C' THEN 'Fundamental incompleto'
        WHEN 'D' THEN 'Fundamental completo - EM incompleto'
        WHEN 'E' THEN 'Ensino médio completo - Ensino superior incompleto'
        WHEN 'F' THEN 'Superior completo'
        WHEN 'G' THEN 'Pos graduacao'
        WHEN 'H' THEN 'Nao sabe'
        ELSE Q002
    END AS serie_estudou_mae,
    CASE Q006
        WHEN 'A' THEN 'Nenhuma renda'
        WHEN 'B' THEN 'Ate 1320 reais'
        WHEN 'C' THEN 'De 1320,01 ate 1980 reais'
        WHEN 'D' THEN 'De 1908,01 ate 2640 reais'
        WHEN 'E' THEN 'De 2648,01 ate 3300 reais'
        WHEN 'F' THEN 'De 3300,01 ate 3960 reais'
        WHEN 'G' THEN 'De 3960,01 ate 5280 reais'
        WHEN 'H' THEN 'De 5280,01 ate 6600 reais'
        WHEN 'I' THEN 'De 6600,01 ate 7920 reais'
        WHEN 'J' THEN 'De 7920,01 ate 9240 reais'
        WHEN 'K' THEN 'De 9240,01 ate 10560 reais'
        WHEN 'L' THEN 'De 10560,01 ate 11880 reais'
        WHEN 'M' THEN 'De 11880,01 ate 13200 reais'
        WHEN 'N' THEN 'De 13200,01 ate 15840 reais'
        WHEN 'O' THEN 'De 15840,01 ate 19800 reais'
        WHEN 'P' THEN 'De 19800,01 ate 26400 reais'
        WHEN 'Q' THEN 'Acima de 26400 reais'
        ELSE Q006
    END AS faixa_renda_mensal_familia,
    CASE Q007
        WHEN 'A' THEN 0
        WHEN 'B' THEN 1
        WHEN 'C' THEN 2
        WHEN 'D' THEN 3
        ELSE CAST(Q007 AS INTEGER)
    END AS empreg_domestico,
    CASE Q008
        WHEN 'A' THEN 0
        WHEN 'B' THEN 1
        WHEN 'C' THEN 2
        WHEN 'D' THEN 3
        WHEN 'E' THEN 4
        ELSE CAST(Q008 AS INTEGER)
    END AS qtd_banheiros_residencia,
    CASE Q009
        WHEN 'A' THEN 0
        WHEN 'B' THEN 1
        WHEN 'C' THEN 2
        WHEN 'D' THEN 3
        WHEN 'E' THEN 4
        ELSE CAST(Q009 AS INTEGER)
    END AS qtd_quartos_residencia,
    CASE Q010
        WHEN 'A' THEN 0
        WHEN 'B' THEN 1
        WHEN 'C' THEN 2
        WHEN 'D' THEN 3
        WHEN 'E' THEN 4
        ELSE CAST(Q010 AS INTEGER)
    END AS qtd_carros_residencia,
    CASE Q011
        WHEN 'A' THEN 0
        WHEN 'B' THEN 1
        WHEN 'C' THEN 2
        WHEN 'D' THEN 3
        WHEN 'E' THEN 4
        ELSE CAST(Q011 AS INTEGER)
    END AS qtd_motos_residencia,
    CASE Q012
        WHEN 'A' THEN 0
        WHEN 'B' THEN 1
        WHEN 'C' THEN 2
        WHEN 'D' THEN 3
        WHEN 'E' THEN 4
        ELSE CAST(Q012 AS INTEGER)
    END AS qtd_geladeira_residencia,
    CASE Q013
        WHEN 'A' THEN 0
        WHEN 'B' THEN 1
        WHEN 'C' THEN 2
        WHEN 'D' THEN 3
        WHEN 'E' THEN 4
        ELSE CAST(Q013 AS INTEGER)
    END AS qtd_freezer_residencia,
    CASE Q014
        WHEN 'A' THEN 0
        WHEN 'B' THEN 1
        WHEN 'C' THEN 2
        WHEN 'D' THEN 3
        WHEN 'E' THEN 4
        ELSE CAST(Q014 AS INTEGER)
    END AS qtd_maq_lavar_roupa_residencia,
    CASE Q015
        WHEN 'A' THEN 0
        WHEN 'B' THEN 1
        WHEN 'C' THEN 2
        WHEN 'D' THEN 3
        WHEN 'E' THEN 4
        ELSE CAST(Q015 AS INTEGER)
    END AS qtd_maq_secar_roupa_residencia,
    CASE Q016
        WHEN 'A' THEN 0
        WHEN 'B' THEN 1
        WHEN 'C' THEN 2
        WHEN 'D' THEN 3
        WHEN 'E' THEN 4
        ELSE CAST(Q016 AS INTEGER)
    END AS qtd_microondas_residencia,
    CASE Q017
        WHEN 'A' THEN 0
        WHEN 'B' THEN 1
        WHEN 'C' THEN 2
        WHEN 'D' THEN 3
        WHEN 'E' THEN 4
        ELSE CAST(Q017 AS INTEGER)
    END AS qtd_lavalouca_residencia,
    CASE Q018
        WHEN 'A' THEN 0
        WHEN 'B' THEN 1
        ELSE CAST(Q018 AS INTEGER)
    END AS aspirador_po_residencia,
    CASE Q019
        WHEN 'A' THEN 0
        WHEN 'B' THEN 1
        WHEN 'C' THEN 2
        WHEN 'D' THEN 3
        WHEN 'E' THEN 4
        ELSE CAST(Q019 AS INTEGER)
    END AS qtd_televisao_cores_residencia,
    CASE Q021
        WHEN 'A' THEN 0
        WHEN 'B' THEN 1
        ELSE CAST(Q021 AS INTEGER)
    END AS tv_assinatura_residencia,
    CASE Q022
        WHEN 'A' THEN 0
        WHEN 'B' THEN 1
        WHEN 'C' THEN 2
        WHEN 'D' THEN 3
        WHEN 'E' THEN 4
        ELSE CAST(Q022 AS INTEGER)
    END AS qtd_celulares_residencia,
    CASE Q024
        WHEN 'A' THEN 0
        WHEN 'B' THEN 1
        WHEN 'C' THEN 2
        WHEN 'D' THEN 3
        WHEN 'E' THEN 4
        ELSE CAST(Q024 AS INTEGER)
    END AS qtd_computadores_residencia,
    CASE Q025
        WHEN 'A' THEN 0
        WHEN 'B' THEN 1
        ELSE CAST(Q025 AS INTEGER)
    END AS acesso_internet
FROM
  enem_2023
WHERE
  TP_PRESENCA_CN = 1
  AND TP_PRESENCA_CH = 1
  AND TP_PRESENCA_LC = 1
  AND TP_PRESENCA_MT = 1;