# Pacote de submissão — IJED (International Journal of Educational Development)

Gerado em 2026-07-03 a partir de `../manuscript/src/` (fontes LaTeX).
Guia de autores: verificado contra o PDF oficial de 03/07/2026.

## Arquivos deste pacote → upload no Editorial Manager

| Arquivo | Tipo no EM | Nota |
|---|---|---|
| `cover_letter.pdf` | Cover Letter | Pitch IJED + transparência sobre a dissertação + double-blind |
| `title_page.pdf` | Title Page (separado do manuscrito) | Autores, afiliações, corresponding, CRediT, competing interests, funding, data availability, declaração de IA |
| `manuscript_anonymized.pdf` | Manuscript (anonymized) | 0 vestígios de identidade (verificado por grep no texto do PDF); repo link retido |
| `highlights.txt` | Highlights | 5 bullets ≤85 chars |
| `Figure_1.png` | Figure | pred_vs_causal, 300 dpi (3579 px) |
| `Figure_2.png` | Figure | mechanism, 300 dpi (2669 px) |
| `Figure_3.pdf` | Figure | DAG vetorial (standalone TikZ) |

O EM também vai pedir os **fontes editáveis** (.tex): usar `manuscript/src/`
(main_anon.tex + sections/ + mybibfile.bib + mypreamble.sty + figures/).

## Como regenerar

Em `../manuscript/src/`:
- Manuscrito cego: `latexmk -pdf main_anon.tex` (define `\ANONSUBMISSION`;
  o bloco de autores em `sections/titleAbstract.tex` e o link do repositório
  em `sections/methodology.tex` ficam de fora)
- Versão com autores: `latexmk -pdf main.tex`
- Title page: `latexmk -pdf title-page.tex`
- Cover letter: `latexmk -pdf cover-letter.tex`
- Figura 3: `latexmk -pdf figure3_dag.tex`

## Conformidade com o Guide for Authors (verificado)

- [x] Double-anonymized: title page e manuscrito em arquivos separados
- [x] Abstract ≤250 palavras (~245)
- [x] Keywords: 7 (máx. 7)
- [x] Highlights: arquivo separado, 5 × ≤85 chars, "highlights" no nome
- [x] Referências numeradas [n] (estilo oficial do IJED; sem exigência estrita na submissão)
- [x] Declaração de IA generativa: seção antes das referências no manuscrito + title page
- [x] Tabelas como texto editável; sem réguas verticais
- [x] Figuras ≥300 dpi como arquivos separados (Figure_1/2/3)
- [x] Tabelas suplementares numeradas S1–S8 (contador próprio no apêndice)
- [x] Sem mapas (enem_map.png não é usado no manuscrito)
- [x] Inglês britânico consistente (0 grafias americanas no grep)
- [x] Seções numeradas (elsarticle); double spacing + line numbers (`[review]`)

## Pendências HUMANAS antes de submeter (Lucas)

1. **Funding:** title-page.tex usa a frase padrão "sem financiamento específico".
   Se houve bolsa (CAPES/CNPq), trocar pela fórmula "supported by ... [grant number ...]".
2. **Repositório anonimizado:** o texto promete o link ao editor "on request" —
   se preferir link ativo já na submissão, criar espelho em anonymous.4open.science
   e inserir no manuscrito cego.
3. **Sign-off do orientador** na versão final (main.pdf) antes do upload.
4. **Conta no Editorial Manager** (lucas.maretti@gmail.com) + ORCID.
5. **Sugestões de revisores** (o EM costuma pedir 3): perfis — economia da educação
   Brasil/LatAm; inferência causal aplicada a educação; large-scale assessments.
6. Declarations tool da Elsevier (competing interests) durante o fluxo de submissão.
