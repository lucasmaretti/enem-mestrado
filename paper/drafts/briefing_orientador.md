# Briefing — paper reformulado (para a reunião com o orientador)

*ENEM 2023 · renda e desempenho · versão pós-revisão de 2026-03-05*

---

## Por que reformulámos
Um parecer pré-submissão apontou um **erro conceptual** no tratamento da escolaridade
dos pais. Ao corrigi-lo, o achado antigo (Sobral) caiu — mas surgiu uma história
**mais honesta e mais forte**. Não é recuo; é amadurecimento.

## O erro que corrigimos (o ponto-chave)
A dissertação tratava a escolaridade dos pais como um *canal* da renda
(renda → educação dos pais → nota).

> "É como dizer que a renda atual da família causou o diploma dos pais. Mas o
> diploma veio décadas antes — a seta está invertida no tempo."

A escolaridade dos pais é uma **causa comum** (pais mais escolarizados têm mais renda
*e* filhos com mais nota) — um **confundidor**, não um canal. O "milagre de Sobral"
era um artefacto desse erro.

## O que fizemos (em linguagem simples)
- **Medir o efeito certo:** comparar alunos parecidos em tudo (idade, sexo, raça,
  escolaridade dos pais) menos na renda. Dois métodos diferentes → mesma resposta.
- **Corrigir quem faltou:** ~30% dos inscritos não completam a prova, e são os mais
  pobres. Ajustámos para isso.
- **Testar o mecanismo:** a renda ajuda por *comprar coisas* (bens)? Medimos.
- **Testar a robustez:** e se houver algo importante que não medimos? Teste formal.

## Os três achados principais
1. **Efeito real, mas modesto** — ~35 pontos no ENEM (~⅓ de desvio-padrão),
   consistente nas 5 cidades. Dentro de cada cidade, o gap bruto acima/abaixo da
   mediana é 56–72 pts; **só ~metade sobrevive** ao ajuste.
2. **Quase não passa por bens materiais** — o canal material é real e significativo,
   mas **pequeno (~6–21%, ~10% típico)**. O efeito é ~85–90% **direto**, por canais
   que não observamos. *(Dizer "pequeno", não "zero" — o IC exclui o zero.)*
3. **Frágil a fatores não medidos** — pergunta: quão forte (em "unidades de
   escolaridade dos pais") teria de ser um confundidor não-observado para *derrubar* o
   efeito? Resposta: **tão forte quanto a própria escolaridade dos pais (1×) já basta**.

> "Imagina que famílias ricas também têm mais 'cultura acadêmica' em casa — livros,
> expectativas, rotina — que não medimos. Os 35 pontos podem ser essa cultura, não o
> dinheiro. E dar dinheiro não cria essa cultura."

## As duas vertentes de aprofundamento (perguntas diferentes!)
- **Mecanismo (mediação):** *por que canal* a renda age? Não testa confundimento.
  Achado: o canal material é pequeno (~10%) — o efeito é quase todo direto.
- **Sensibilidade (`sensemakr`):** *e se faltar um confundidor?* Não simula nada — é
  uma fórmula analítica de viés de variável omitida; mede a força de um confundidor
  pelo R² parcial e calibra-a contra uma covariável observada (escolaridade dos pais
  como régua). Achado: um confundidor 1× escolaridade dos pais já zera o efeito.

> A concordância entre PSM, AIPW e OLS é robustez de **método** (o número não é
> artefacto da técnica) — **distinta** da robustez a confundimento. Duas camadas:
> *como estimamos* (sólida ✓) e *a hipótese causal em si* (frágil).

## A nova história
> "Prever não é explicar a causa. O ML diz que a renda é o maior preditor da nota;
> mas, subindo a escada da causalidade, o efeito encolhe, não passa por bens, e é
> frágil. O gap é, em larga medida, vantagem familiar que a renda acompanha mas não
> compra."

**Política:** transferências de renda, sozinhas, são alavanca fraca — e isto é
robusto (se parte do efeito for fundo familiar, dar dinheiro faria ainda menos).

## Estratégia narrativa
A espinha é uma **deflação guiada pela escada de Pearl**. Partimos do degrau
preditivo — o ML aponta a renda como o maior preditor da nota, a leitura ingénua de
política — e subimos ao degrau causal, onde a história se esvazia em três passos: o
efeito encolhe (~metade sobrevive), quase não passa por bens (~10%) e é frágil a fundo
familiar. A mensagem central é **importância preditiva ≠ importância causal/de
política**: o gap é, em larga medida, vantagem familiar não-material que a renda
*acompanha mas não compra*. Posicionamos isto como paper **substantivo** (desigualdade
educacional, política), com a causalidade como **lente, não como tópico** — não há
novidade metodológica, e é a substância que ganha em periódicos de educação aplicada.
O remate de política — transferências de renda, sozinhas, são alavanca fraca — é
**robusto à própria limitação**: se parte do efeito for confundimento, dar dinheiro
faz ainda menos.

## Por que é melhor
- Sobrevive à revisão por pares (a versão antiga não sobreviveria).
- Conclusão de política forte e resiliente à própria limitação.
- Liga-se à tese "da predição à causalidade" e é atual (ML guiando política).
- Encaixa em economia/desenvolvimento da educação aplicada.

## Se ele perguntar
- *Perdemos o paper?* Não — temos um melhor.
- *Por que largar Sobral?* O achado dependia do erro; corrigido, dissolve-se.
- *Ainda é significativo?* Sim, robusto a seleção e método; ressalva = confundimento
  não-observado, declarado honestamente.
- *É paper de métodos?* Não — substância é o tema; causalidade é a lente.

## Referências-chave (métodos)
- Sensibilidade a confundimento não-observado: **Cinelli, C. & Hazlett, C. (2020).**
  *Making sense of sensitivity: extending omitted variable bias.* JRSS-B, 82(1),
  39–67. (pacote `sensemakr`)
- AIPW / duplamente robusto: Glynn & Quinn (2010), *Political Analysis*; Robins,
  Rotnitzky & Zhao (1994).
- Pareamento + erros Abadie-Imbens: Abadie & Imbens (2006), *Econometrica*.
- Mediação causal: Imai, Keele & Tingley (2010), *Psychological Methods*.
- Escada da causalidade: Pearl (2009), *Causality*.
