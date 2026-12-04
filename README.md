# Algoritmo Genético para Posicionamento de Antenas

Trabalho de AED: um Algoritmo Genético (AG) em MATLAB que escolhe **onde** instalar antenas e **quantas** usar (de 1 a 5) numa região quadrada de **200 km²** no primeiro quadrante. Cada antena cobre um círculo de **raio 10 km** (diâmetro 20 km). O objetivo é maximizar a área coberta e, ao mesmo tempo, usar o menor número possível de antenas.

O código roda em MATLAB (R2016b ou mais novo) e em GNU Octave (testado no 8.4), sem toolboxes.

---

## 1. Como executar

```matlab
main               % 10 execuções independentes + estatísticas + melhor solução + gráficos
estudo_parametros  % efeito dos parâmetros do AG e do peso w do fitness
demo_animacao      % AG evoluindo em tempo real (bom para gravar o vídeo)
```

Todos os parâmetros ficam em `config_ag.m`: população, gerações, taxas de cruzamento e de mutação, elitismo, torneio, tipo de cruzamento, peso do fitness, resolução da grade etc. Os resultados são salvos em `resultados/`.

| Arquivo | Função |
|---|---|
| `config_ag.m` | Parâmetros do problema e do AG |
| `ag_antenas.m` | Laço principal do AG (uma execução) |
| `inicializar_populacao.m` | População inicial aleatória |
| `calcular_cobertura.m` / `criar_grade.m` | Cálculo da área coberta (união, sem contar sobreposição em dobro) |
| `avaliar_populacao.m` | Função fitness |
| `selecao_torneio.m` | Seleção por torneio |
| `cruzamento.m` | Cruzamento uniforme por antena ou BLX-α |
| `mutacao.m` | Mutação gaussiana das posições e liga/desliga das antenas |
| `reparar.m` | Garante pelo menos uma antena ativa |
| `plotar_solucao.m`, `plotar_evolucao.m`, `desenhar_quadro.m` | Gráficos e animação |
| `avaliar_configuracao.m` | Roda N vezes uma configuração e resume (usado no estudo) |

---

## 2. Modelagem

### 2.1 Região
Interpretamos "região quadrada de 200 km²" literalmente, isto é, um quadrado de **área** 200 km², com lado L = √200 ≈ 14,142 km e ocupando [0, L] × [0, L]. A área é configurável (`config_ag(area)`), então o mesmo código também resolve outras regiões.

> **Observação importante.** A meia-diagonal desse quadrado vale L·√2/2 = √100 = **10 km**, exatamente o raio da antena. Logo, **uma única antena no centro (7,071; 7,071) cobre 100% da região**, e o ótimo teórico é F* = 1 − 0,02·1 = **0,98**. Isso dá um gabarito analítico para validar o AG. Como esse cenário é fácil, o estudo de parâmetros (Seção 4) usa também uma região de 800 km², em que são necessárias 4 antenas.

### 2.2 Indivíduo (cromossomo)
Cada indivíduo é um vetor real com 3·M = 15 genes:

```
[ x1 x2 x3 x4 x5 | y1 y2 y3 y4 y5 | a1 a2 a3 a4 a5 ]
```

- `xi, yi` ∈ [0, L]: centro da antena *i*, em km.
- `ai` ∈ {0, 1}: indica se a antena *i* é instalada.

Com isso, o número de antenas (1 a 5) é decidido pela própria evolução. Usar coordenadas reais, e não binárias, evita a perda de precisão e os "penhascos de Hamming" da codificação binária. Como os genes ficam truncados em [0, L], **toda antena permanece dentro da região**. O operador de reparo impede indivíduos sem nenhuma antena.

### 2.3 Cálculo da área coberta
A região é discretizada numa grade regular de R × R pontos, um no centro de cada célula. Um ponto está coberto se sua distância até alguma antena ativa é ≤ 10 km, e a cobertura é dada por:

C = (pontos cobertos por ≥ 1 antena) / (total de pontos),  área = C · L²

- Cada ponto conta **uma única vez**, então **sobreposições entre antenas são descontadas** automaticamente.
- Só existem pontos dentro do quadrado, então **a parte do círculo fora da região é ignorada**.
- Fórmulas exatas de interseção entre até 5 círculos recortados por um quadrado (inclusão-exclusão) seriam complexas e frágeis. Monte Carlo introduziria ruído no fitness. A grade é determinística, simples e vetorizada.
- Durante a evolução usamos R = 200 (célula de ≈ 0,005 km²). O resultado final é reavaliado com R = 1000 (célula de 0,0002 km²) para os valores reportados.

### 2.4 Função fitness

**F = C − w · n**, com **w = 0,02**

- C ∈ [0, 1]: fração coberta da região (já sem sobreposição).
- n ∈ {1, …, 5}: número de antenas ativas.
- w: custo de uma antena, medido em fração da área da região.

**Justificativa.**
1. As duas parcelas ficam na mesma unidade (fração da região), o que torna w interpretável. Com w = 0,02, **uma antena extra só compensa se acrescentar mais de 2% da região (4 km²) de cobertura nova**.
2. A cobertura continua sendo o objetivo principal. Uma antena a menos (ganho de 0,02) nunca compensa perder mais de 2% de cobertura. Isso evita soluções "baratas" que deixam a região descoberta.
3. Ao mesmo tempo, antenas redundantes ou quase redundantes (muita sobreposição) são penalizadas, o que impulsiona a minimização.
4. O estudo da Seção 4.3 mostra que valores muito pequenos (w = 0,005) deixam antenas redundantes sobreviverem e que valores grandes (w = 0,2) sacrificam cobertura. Por isso w = 0,02 é um meio-termo adequado.

---

## 3. Algoritmo Genético

```
gera população aleatória e avalia
para g = 1 .. G
    copia os E melhores (elitismo)
    enquanto a nova população não estiver completa
        escolhe 2 pais por torneio de tamanho k
        com probabilidade Pc, aplica cruzamento
        aplica mutação a cada filho e repara
    avalia a nova população e registra o histórico
```

| Operador | Implementação | Motivo |
|---|---|---|
| **Seleção** | Torneio (k = 3) | Pressão seletiva ajustável por k e independente da escala do fitness |
| **Cruzamento** | *Uniforme por antena* (padrão): cada uma das 5 vagas vem inteira (x, y, a) de um dos pais. Opcional: **BLX-α** nas coordenadas | Uma antena bem posicionada é um "bloco construtivo" que passa ao filho sem ser desmontado |
| **Mutação** | Gaussiana N(0, σ) em cada coordenada, com prob. Pm = 0,10, e truncamento em [0, L]. σ cai linearmente de 0,15·L para 0,01·L. Cada antena liga ou desliga com prob. 0,05 | σ grande no início favorece a exploração e σ pequeno no fim favorece o ajuste fino. O liga/desliga é o que permite variar o número de antenas |
| **Elitismo** | Os 2 melhores passam intactos | Garante que o melhor fitness nunca piora |
| **Reparo** | Se nenhuma antena estiver ativa, ativa uma aleatória | Mantém todas as soluções válidas |

**Parâmetros padrão:** população 60, 150 gerações, Pc = 0,85, Pm = 0,10, Pm_ativ = 0,05, elite 2, torneio 3, w = 0,02.

---

## 4. Resultados

### 4.1 Dez execuções no cenário do enunciado (200 km²)
Sementes 2027 a 2036. Os valores foram reavaliados com grade 1000 × 1000 (`resultados/execucoes.csv`).

| Exec | Antenas | Área [km²] | Cobertura [%] | Fitness | Geração de convergência |
|---|---|---|---|---|---|
| 1 | 1 | 199,9960 | 99,998 | 0,97998 | 6 |
| 2 | 1 | 199,9988 | 99,999 | 0,97999 | 10 |
| 3 | 1 | 199,9994 | 100,000 | 0,98000 | 5 |
| 4 | 1 | 199,9994 | 100,000 | 0,98000 | 14 |
| 5 | 1 | 199,9980 | 99,999 | 0,97999 | 12 |
| **6** | **1** | **199,9996** | **100,000** | **0,98000** | **2** |
| 7 | 1 | 199,9988 | 99,999 | 0,97999 | 13 |
| 8 | 1 | 199,9980 | 99,999 | 0,97999 | 8 |
| 9 | 1 | 199,9996 | 100,000 | 0,98000 | 7 |
| 10 | 1 | 199,9968 | 99,998 | 0,97998 | 7 |
| **Média ± desvio** | 1,0 ± 0 | 199,9984 ± 0,0012 | 99,999 ± 0,001 | 0,97999 ± 0,00001 | 8,4 ± 3,8 |

**Melhor solução encontrada (execução 6)**

| | |
|---|---|
| Posição da antena | **(7,0720; 7,0551) km** (ótimo analítico: (7,0711; 7,0711), diferença de 0,016 km) |
| Antenas utilizadas | **1** |
| Área coberta | **199,9996 km²** de 200 km² |
| Percentual de cobertura | **≈ 100,00%** |
| Área sobreposta | 0 km² |
| Fitness | **0,98000** (= ótimo teórico) |

![Melhor solução](resultados/melhor_solucao.png)
![Evolução](resultados/evolucao_melhor.png)
![Execuções](resultados/execucoes.png)

**Análise.** As 10 execuções chegaram ao mesmo tipo de solução (1 antena perto do centro), com desvio-padrão de fitness de 10⁻⁵. A diferença entre elas está só no ajuste fino da posição: como os cantos do quadrado ficam exatamente sobre o círculo, qualquer deslocamento descobre uma lasca minúscula de um canto. O AG convergiu em média em 8 gerações. Na população inicial, os indivíduos com 2 a 5 antenas já cobrem quase tudo, mas são penalizados pelo custo w·n. A pressão seletiva favorece rapidamente os de 1 antena próxima ao centro, e a mutação gaussiana com σ decrescente faz o ajuste fino. A curva da **média** da população oscila abaixo da melhor porque a mutação continua gerando diversidade (exploração). A curva da **melhor** é monótona por causa do elitismo.

### 4.2 Efeito dos parâmetros do AG
Para que as diferenças apareçam, o estudo usa um cenário mais difícil com o **mesmo código**: região de 800 km² (lado 28,28 km), limitada a 100 gerações. Nesse cenário, 4 antenas cobrem 100%, então F* = 0,92. A solução encontrada tem a forma de um "cata-vento" de 4 antenas e mostra que o ótimo **não é único**.

![Solução 800 km²](resultados/solucao_800km2.png)

Cada configuração varia um parâmetro a partir da base, com 10 execuções e as mesmas sementes (`resultados/estudo_parametros.csv`). "Sucesso" significa chegar a menos de 0,001 de F*.

| Configuração | F médio | Desvio | Sucesso | Geração de conv. | Tempo/exec* |
|---|---|---|---|---|---|
| Base (Pop 60, Pc 0,85, Pm 0,10, E 2, k 3) | 0,91997 | 0,00003 | 100% | 34,9 | 11,1 s |
| Pop = 20 | 0,91789 | 0,00629 | **90%** | 40,4 | 3,7 s |
| Pop = 120 | 0,91999 | 0,00002 | 100% | **24,5** | 21,1 s |
| Pc = 0 (sem cruzamento) | 0,91993 | 0,00008 | 100% | 35,8 | 10,5 s |
| Pc = 0,5 | 0,91996 | 0,00005 | 100% | 31,8 | 10,9 s |
| Pm = 0,02 | 0,91989 | 0,00007 | 100% | 47,6 | 10,9 s |
| Pm = 0,30 | 0,91998 | 0,00002 | 100% | 55,1 | 10,7 s |
| Elite = 0 | 0,91996 | 0,00006 | 100% | 38,0 | 10,6 s |
| Elite = 6 | 0,91998 | 0,00002 | 100% | 28,8 | 10,3 s |
| Torneio k = 2 | 0,91996 | 0,00003 | 100% | 37,0 | 10,9 s |
| Torneio k = 6 | 0,91997 | 0,00003 | 100% | 29,7 | 10,8 s |
| Cruzamento BLX-α | **0,92000** | **0,00001** | 100% | **22,6** | 10,5 s |
| σ fixo (sem decaimento) | 0,91989 | 0,00014 | 100% | 34,5 | 10,8 s |

\*Tempo medido no GNU Octave. No MATLAB a execução é mais rápida.

![Estudo de parâmetros](resultados/estudo_parametros.png)

**Discussão.**
- **População:** é o parâmetro de maior impacto. Com 20 indivíduos houve 1 falha em 10 (ficou preso numa configuração de 5 antenas, F = 0,90) e o desvio aumentou 200 vezes. Com 120 a convergência foi a mais rápida, mas o custo por execução dobrou.
- **Mutação:** Pm muito baixa (0,02) deixa a convergência lenta e o refinamento pior, por falta de exploração. Pm alta (0,30) chega ao ótimo, mas demora mais a estabilizar porque perturba demais as boas soluções. Pm ≈ 0,10 foi o melhor equilíbrio.
- **σ decrescente:** com σ fixo o ajuste fino final fica pior (maior desvio e menor F mínimo). Isso confirma que reduzir σ ao longo das gerações ajuda no refinamento.
- **Cruzamento:** sem cruzamento (Pc = 0) o AG ainda funciona, pois a mutação gaussiana sozinha faz uma busca local eficiente, mas fica ligeiramente mais lento e menos preciso. O BLX-α deu o melhor resultado neste problema contínuo: ele interpola as posições dos pais e acelera o ajuste fino.
- **Elitismo e torneio:** mais elitismo ou torneios maiores aumentam a pressão seletiva e aceleram a convergência. Neste problema isso não custou qualidade, mas em problemas mais multimodais aumenta o risco de convergência prematura. Sem elitismo, o melhor indivíduo pode se perder entre gerações.

### 4.3 Efeito do peso w do fitness (800 km², 150 gerações)

| w | Antenas (média) | Cobertura média |
|---|---|---|
| 0,005 | 4,4 | 99,999% |
| **0,02** | **4,0** | **99,999%** |
| 0,05 | 4,0 | 99,998% |
| 0,10 | 3,9 | 98,796% |
| 0,20 | 2,0 | 69,241% |

![Estudo do peso](resultados/estudo_peso.png)

Com w muito pequeno, o ganho por remover uma antena redundante é tão pequeno que antenas desnecessárias sobrevivem (média de 4,4). Com w grande, o AG prefere economizar antenas mesmo deixando 30% da região descoberta. A faixa de w entre 0,02 e 0,05 produz o comportamento pedido: cobertura máxima com o mínimo de antenas.

---

## 5. Conclusões
- O AG encontrou em **10 de 10 execuções** a solução ótima do enunciado: **1 antena no centro da região, cobrindo ≈ 100% dos 200 km²**. Isso concorda com a análise geométrica, já que a meia-diagonal do quadrado é igual ao raio.
- A codificação com bit de ativação permitiu otimizar ao mesmo tempo **posição e quantidade** de antenas.
- O cálculo por grade descontou corretamente as sobreposições e a área fora da região.
- Entre os parâmetros, **tamanho da população** e **taxa de mutação** foram os mais influentes. Elitismo garantiu monotonicidade, e o σ decrescente melhorou o refinamento final.

---

## 6. Roteiro sugerido para o pitch (3 a 5 min)
1. **(30 s)** Problema: região, antenas, objetivo duplo.
2. **(60 s)** Modelagem: cromossomo, cálculo de área por grade e fitness F = C − 0,02·n.
3. **(90 s)** `demo_animacao` rodando: 200 km² (converge para 1 antena central) e 800 km² (4 antenas se organizando).
4. **(45 s)** `main`: tabela das 10 execuções e melhor solução.
5. **(45 s)** Estudo de parâmetros: população, mutação e peso w.
6. **(15 s)** Conclusão.
