# Script MATLAB per il 2° compitino di Ricerca Operativa

Questi script risolvono gli esercizi del compito (formato della simulazione del 2-12-26) e stampano **tutti i passaggi intermedi** e le **tabelle** come vanno scritte nel compito. Servono come doppia verifica di quello che fai a mano.

Requisiti: MATLAB con **Symbolic Math Toolbox** (serve solo per la parte PNL). Funzionano anche con GNU Octave (`pkg load symbolic`).

## Come si usano

**Il modo più comodo: i due file `ACTIVE_SCRIPT_...`.** Hanno tutto il compito in un file, con ogni impostazione scritta per esteso e commentata (`ESEGUI`, `STAMPA`, `RETE`, `ES1`, `ES2a`, `ES2b`, `ES3`, `ES4`). I default sono quelli della simulazione del 2-12: cambi i numeri e premi F5.

- `ACTIVE_SCRIPT_COEFFICIENTI.m`: per la PNL scrivi solo i 6 coefficienti di ogni quadratica, nell'ordine `[x1^2 x1*x2 x2^2 x1 x2 costante]`. Esempio: `-x1 + 3*x2^2` → `[0 0 3 -1 0 0]`. Le funzioni ricostruite sono nella sezione DATI, da confrontare con il testo.
- `ACTIVE_SCRIPT_GENERICO.m`: f, g, h scritte come espressioni qualsiasi in `x1`, `x2`.
- I punti si scrivono come testo: `{'(1, 0)', '(-1/6, sqrt(143)/6)'}`; `{}` = lo script li trova tutti.
- Una radice tra i coefficienti si scrive `sqrt(sym(2))`: con `sqrt(2)` lo script si ferma e lo segnala, invece di approssimarla.
- **Ogni esercizio ha tre sezioni, sempre nello stesso ordine:**
  1. `==== DATI ====`: i dati che hai inserito (tabella archi con c e u, b, T/U, f e vincoli, punti, x0...). Confrontali con il testo prima di tutto.
  2. `==== TABELLE ====`: le tabelle del compito (base data, passi, Dijkstra, FFEK, tabella LKKT, gradiente proiettato, Frank-Wolfe) e le risposte. Sono quelle da confrontare con le tue.
  3. `==== CALCOLI ====`: tutti i passaggi, per trovare dove hai sbagliato.
- **Le intestazioni hanno sempre la stessa forma per lo stesso tipo di cosa:**
  - `#### ESERCIZIO ...` = inizio di un esercizio (la fine è dove inizia il successivo);
  - `==== ... ====` = sezione (DATI, TABELLE, CALCOLI);
  - `---- ... ----` = un metodo dentro la sezione (es. "Simplesso su reti", "FFEK dal flusso dato", "Riprova: LKKT completo");
  - `>> ...` = un passo (Base 0, Passo 1, iter 2, Ricerca 1, Punto (1, 0), ...);
  - `[...]` = il nome della tabella o del blocco che segue (Base data, Bellman, Flusso della base 1, Tabella LKKT, ...).
- `STAMPA.riassunto`: `'inizio'` (default: DATI, TABELLE, CALCOLI), `'fine'` (DATI, CALCOLI, TABELLE: le tabelle in fondo, le vedi senza scorrere), `'solo'` (DATI e TABELLE, niente calcoli), `'diretto'` (i CALCOLI escono mentre li fa, poi le TABELLE: utile se lo script sembra fermo). Se nel tuo ACTIVE_SCRIPT manca la riga, vale `'inizio'`.
- In MATLAB intestazioni e risultati sono in grassetto, gli avvisi in rosso (in Octave anche colori diversi per tipo). `STAMPA.colori = false` per il testo semplice (con `diary`).
- `esempio_simulazione_2_12.m` e `esempi_simulazioni_2compitino.m` chiamano le funzioni una per una: lì non ci sono le sezioni DATI/TABELLE/CALCOLI, l'output resta nell'ordine dei calcoli.

1. In MATLAB vai nella cartella `Script MATLAB` (oppure `addpath` sulla cartella).
2. Apri `esempio_simulazione_2_12.m`: è il compito del 2-12 risolto per intero. Copialo e cambia i dati.
3. `esempi_simulazioni_2compitino.m` risolve le 5 simulazioni (una sezione `%%` per esercizio; esegui con Ctrl+Invio).

Se l'output è lungo, salvalo in un file: `diary('output.txt'); ...; diary off`.

### Tempi (non è bloccato)

Gli script non chiedono mai input e finiscono da soli. Le parti di rete sono istantanee; quelle di PNL usano il calcolo simbolico e i controlli numerici, quindi sono lente:

- una sezione PNL: da 10 a 20 secondi (la prima volta anche di più, perché MATLAB avvia il motore simbolico);
- `esempio_simulazione_2_12.m` intero (F5): circa 40 secondi;
- `esempi_simulazioni_2compitino.m` intero (F5): circa 2-3 minuti, perché fa tutte e 5 le simulazioni.

Mentre lavora, in basso a sinistra MATLAB scrive *Busy*; con gli ACTIVE_SCRIPT un esercizio compare tutto insieme quando è finito. Per vedere un esercizio alla volta clicca nella sezione e premi **Ctrl+Invio** (Esegui sezione) invece di F5. Se vuoi davvero interrompere: **Ctrl+C** nella Command Window.

### All'esame: come non perdere tempo

- **Reti (es. 1 e 2):** sempre meno di un secondo (provate su 600 reti casuali, ottimo controllato con un altro risolutore).
- **Es. 3, scrivi i punti** del testo in `ES3.punti`: è il caso veloce ed esatto. Con `ES3.punti = {}` lo script cerca da solo i punti LKKT; se le soluzioni hanno radici "brutte" (equazioni di 3° o 4° grado) la ricerca può durare minuti e a volte perde dei punti. In quel caso compare in rosso "la ricerca automatica ha PERSO dei punti LKKT".
- **Usa `ESEGUI`** per calcolare solo gli esercizi che ti servono in quel momento.
- **Se sembra fermo:** Ctrl+C, poi `STAMPA.riassunto = 'diretto';` e rilancia: vedi i calcoli mentre li fa.

## Esercizio 1: simplesso su reti

```matlab
archi = [1 2; 1 3; 2 3; 2 4; 2 6; 3 4; 3 5; 3 6; 4 6; 5 6];
c = [...]; u = [...]; b = [...];          % costi, capacità, bilanci
T = [1 2; 2 3; 3 4; 3 5; 4 6];  U = [1 3];
reti_simplesso(archi, c, u, b, T, U, 2)   % 2 passi
```

- `npassi`: `0` = solo analisi della base, `Inf` = fino all'ottimo.
- Stampa: flusso di base con la visita posticipata per foglie, potenziali con la visita anticipata, tabella di Bellman, tabella *Vettore / T / U / Ammissibile / Degenere / Ottimo*, ogni passo (k, ciclo, C+, C−, θ+, θ−, h, convenienza), tabella dei passi.
- Casi gestiti: arco entrante da L o da U, caso k = h, passo degenere (θ = 0), parità tra archi uscenti, flusso degenere (in quel caso "Ottimo?" viene deciso confrontando con il costo ottimo), base non ammissibile (prova a correggerla spostando un arco tra L e U), unicità del flusso ottimo, archi senza capacità (`u = Inf`), problema di massimo (`struct('obiettivo','max')`), radice diversa (`struct('radice',2)`).

## Esercizio 2a: Dijkstra

```matlab
reti_dijkstra(archi, c, 1)      % radice 1
```

Tabella per iterazione (nodo visitato, π e p di ogni nodo, Q), aggiornamenti, albero, flusso (b_radice = −(n−1), b_i = 1), controllo di Bellman e **se l'albero è unico** (altrimenti dà l'albero alternativo).

## Esercizio 2b: flusso massimo

```matlab
reti_flusso_massimo(archi, u, 1, 6, [5 4 0 5 0 0 4 0 5 4 9])
```

- Controlla il flusso dato (bilanci, capacità, valore). Se non è ammissibile lo dice e non fa il passo.
- Classifica gli archi (0 < x < u, x = u, x = 0), dice se il flusso è di base, degenere (elenca le basi possibili) o non di base (passo impossibile).
- Fa il passo del simplesso con l'arco (6,1) di costo −1 e capacità M; dice il taglio "proposto" dal potenziale.
- FFEK con visita in ampiezza (archi all'indietro compresi), tabella *cammino / δ / x / v* e taglio minimo con la sua capacità.
- Opzioni: `struct('npassi', Inf)`, `struct('ffek', 'entrambi')` (dal flusso dato e da quello nullo), flusso dato `[]` (solo FFEK).

## Esercizio 3: LKKT

```matlab
syms x1 x2 real
f = -x1 + 3*x2^2;
g = [x1^2 + x2^2 - 4; 4*x1 + x2^2 - 4];   % g_i <= 0
h = [];                                     % h_j = 0
opz.punti = [sym([1 0; -2 0]); [-sym(1)/6, sqrt(sym(143))/6]];   % oppure [] per calcolarli
opz.direzioni = [-2 0];                     % direzioni di ascesa/discesa in questo punto
pnl_lkkt(f, g, h, [x1 x2], opz)
```

- Convessità di f e dei vincoli (hessiane), "il problema è convesso o concavo?".
- Regolarità: vincoli lineari, Slater, oppure LICQ; trova i **punti non regolari**.
- Per ogni punto: vincoli attivi, sistema, moltiplicatori (anche **non unici** nei punti non regolari), segni, H_xx L, cono critico, condizione del secondo ordine.
- **Direzioni di ascesa/discesa** (`ES3.direzioni`): prima al primo ordine (d rettilinea ammissibile, segno di ∇f·d); se manca, al secondo ordine: d con ∇f·d = 0 (φ'' = dᵀH_f d) e **lungo il bordo** del vincolo attivo (tangente, λ con ∇f = −λ∇g, φ'' = dᵀ(H_f + λH_g)d: la parabola della restrizione di f al bordo). Il valore f(x + 0.001 d) − f(x) è solo un controllo.
- Ogni conclusione è confrontata con un **controllo numerico** (punti ammissibili vicini): se non coincidono lo segnala.
- Tabella finale *x / λ / μ / f / Max glob / Max loc / Min glob / Min loc / Sella*.
- Per i vincoli lineari di un poliedro basta `g = A*[x1; x2] - b` (es. "il punto (4,5) è ottimo?").

Per scrivere punti con radici usa sempre righe simboliche: `[sym(0), sym(2)]`, `[sqrt(sym(3)), sym(1)]`.

## Esercizio 4: gradiente proiettato e Frank-Wolfe

```matlab
f = -2*x1^2 - 10*x1*x2 + 4*x1 + 10*x2;
A = [-1 -2; -4 3; 3 -2; 2 1];  b = [-3; -1; 9; 13];
pnl_gradiente_proiettato(f, [x1 x2], A, b, [5/3 2/3], 1)
pnl_frank_wolfe(f, [x1 x2], A, b, [5/3 2/3], 1)
```

- **"Il punto x̄ è ottimo?"** (`pnl_ottimo_poliedro`, chiamato da `ES4.punto_ottimo`): prima i trucchi della lezione, ognuno solo dove vale. Ordine: ammissibilità → convessità (autovalori di H) → teorema dei vertici (solo f concava + min o f convessa + max) → direzione ammissibile di discesa/ascesa (vale sempre, dice subito NO) → problema convesso + LKKT ⇒ SÌ → secondo ordine esatto (φ(t) è una parabola) → confronto con vertici e punti stazionari sui lati. Poi la riprova con il calcolo LKKT completo, che segnala se le due risposte non coincidono (`ES4.lkkt_completo = false` per saltarla).
- Numero di passi come sesto argomento; `struct('obiettivo','max')` per i problemi di massimo.
- Gradiente proiettato: vincoli attivi, M, H, d, test sui moltiplicatori quando d = 0 (toglie la riga giusta), t^ con tutti i rapporti, φ(t), passo, tabella *Punto / M / H / Direzione / Max spostamento / Passo / Nuovo punto*.
- Frank-Wolfe: vertici del poliedro, valori del linearizzato (segnala le parità), direzione, φ(t), passo in [0,1], tabella del compito.

## Convenzioni usate (corso Pappalardo)

- Reti: min c'x, Ex = b (entrante − uscente), 0 ≤ x ≤ u; c^π_ij = c_ij + π_i − π_j; Bellman ≥ 0 su L, ≤ 0 su U; arco entrante = primo violatore in ordine lessicografico; ciclo concorde se k ∈ L, discorde se k ∈ U; arco uscente = primo in ordine lessicografico tra quelli che si bloccano.
- Dijkstra: a parità si estrae il nodo di indice minimo; si aggiorna solo con < stretto.
- FFEK: coda FIFO, vicini in ordine crescente di indice.
- PNL: L = f + Σλ g + Σμ h con g ≤ 0; minimo λ ≥ 0, massimo λ ≤ 0, discordi = sella.

## File

| File | Cosa fa |
|---|---|
| `reti_simplesso.m` | simplesso su reti (es. 1) |
| `reti_dijkstra.m` | Dijkstra (es. 2a) |
| `reti_flusso_massimo.m` | flusso massimo: passo del simplesso + FFEK (es. 2b) |
| `pnl_lkkt.m` | LKKT, classificazione, direzioni (es. 3 e "è ottimo?" dell'es. 4) |
| `pnl_gradiente_proiettato.m` | gradiente proiettato (es. 4) |
| `pnl_frank_wolfe.m` | Frank-Wolfe (es. 4) |
| `pnl_ottimo_poliedro.m` | "x̄ è ottimo?" con i trucchi della lezione (es. 4) |
| `esempio_simulazione_2_12.m` | il compito del 2-12 risolto |
| `esempi_simulazioni_2compitino.m` | le 5 simulazioni risolte |
| `ACTIVE_SCRIPT_COEFFICIENTI.m` | il compito intero, PNL con soli coefficienti (default 2-12) |
| `ACTIVE_SCRIPT_GENERICO.m` | il compito intero, PNL con funzioni qualsiasi (default 2-12) |
| `ro_flusso.m` | riquadro evidenziato con il flusso arco per arco |
| `ro_compito.m` | esegue gli esercizi per i due ACTIVE_SCRIPT |
| `ro_*.m` | funzioni di servizio (tabelle, frazioni, simbolici) |
