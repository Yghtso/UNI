# Note sulle simulazioni del 2° compitino

## Cosa ci dice il 1° compitino

La simulazione in classe del 22-10 e il compitino vero del 31-10 avevano **lo stesso schema e lo stesso testo**: cambiavano solo i numeri, più qualche piccola variazione (zaino con 4 oggetti e due capacità, regola del B&B scritta in modo più esplicito, 4-albero invece di 5-albero, "un vincolo violato", nodo di partenza e variabili di branching diversi). Gli argomenti spiegati **dopo** la simulazione non sono usciti.

Per il 2° compitino quindi ci si aspetta:
- **stesso grafo** a 6 nodi e 10 archi del 16-11 e del 2-12, con costi, capacità e bilanci diversi;
- esercizio 1: base data (T, U) → ammissibilità/degenerazione + 1 o 2 passi del simplesso su reti;
- esercizio 2: Dijkstra con albero e flusso + passo del simplesso sul flusso massimo da un flusso dato + FFEK e taglio minimo;
- esercizio 3: PNL con due vincoli (di solito una circonferenza), punti LKKT dati, moltiplicatori e classificazione;
- esercizio 4: poliedro con 4 vincoli, un passo di gradiente proiettato e uno di Frank-Wolfe, "è ottimo?";
- **probabilmente non** Newton e il metodo a passo costante (spiegati dopo la simulazione).

## Le 5 prove

| Prova | Somiglianza al 2-12 | Tranelli principali | ★ domande in più |
|---|---|---|---|
| 1 | molto alta (prova "tipo") | — | progettare una rete a 4 nodi con certe proprietà |
| 2 | alta | passo degenere ($\vartheta = 0$), caso $k = h$, Dijkstra con 2 aggiornamenti, flusso massimo degenere, arco all'indietro in FFEK, sella con $\lambda \ge 0$, gradiente proiettato con due moltiplicatori negativi | aumento della capacità di $(1,2)$ |
| 3 | come il 16-11 | simplesso che si ferma subito, flusso massimo dato non di base, vincolo di uguaglianza in PNL, Frank-Wolfe che non arriva all'ottimo | flusso ottimo alternativo, secondo passo del gradiente proiettato |
| 4 | media (più difficile) | parità a 2 e a 3 nei passi, nodo di transito, taglio minimo diverso da $\{1\}$, gradiente proiettato che si ferma su una sella | quale capacità aumentare, sistema LKKT da risolvere da soli, minimo di $f$ concava su un poliedro |
| 5 | media (più tranelli) | base non ammissibile, flusso massimo dato non ammissibile, albero dei cammini minimi non unico, punto non regolare, problema di massimo | correggere la base, moltiplicatori non unici, secondo passo del gradiente proiettato |

Consiglio: fare la 1 e la 2 a tempo (come se fosse il compitino), poi la 3; la 4 e la 5 servono per allenarsi sui casi strani.
