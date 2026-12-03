# 2026-12-02 Simulazione compitino: soluzioni

Testo della simulazione del 2-12-26 seguito dalle soluzioni complete. Convenzioni del corso (Pappalardo):

- Reti: $\min\ c^Tx,\ Ex = b,\ 0 \le x \le u$ (entrante − uscente $= b_i$, $b_i < 0$ nodo sorgente); flusso di base con la visita posticipata per foglie, potenziali nodali con la visita anticipata dalla radice ($\pi_1 = 0$); costi ridotti $c^\pi_{ij} = c_{ij} + \pi_i - \pi_j$, condizioni di Bellman $c^\pi \ge 0$ su $L$, $c^\pi \le 0$ su $U$.
- PNL: Lagrangiana $L = f + \sum \lambda_i g_i + \sum \mu_j h_j$, vincoli $g_i \le 0$. LKKT: $\nabla_x L = 0$, $\lambda_i g_i = 0$. Per un minimo $\lambda \ge 0$, per un massimo $\lambda \le 0$; moltiplicatori discordi = sella.

I flussi sono sempre scritti nell'ordine lessicografico degli archi:
$$(x_{12},\ x_{13},\ x_{23},\ x_{24},\ x_{26},\ x_{34},\ x_{35},\ x_{36},\ x_{46},\ x_{56})$$
e i potenziali come $(\pi_1, \dots, \pi_6)$.

> [!tip] Confronto con le soluzioni del PDF
> Il PDF riporta solo una parte delle soluzioni (es. 1 al primo passo, es. 3 e 4 in tabella, es. 2 assente). Tutti i risultati qui sotto coincidono con quelli del PDF e sono stati verificati al computer.

---

# Testo

## Esercizio 1

Su ogni nodo è indicato il bilancio e su ogni arco sono indicati, nell'ordine, il costo e la capacità.

```mermaid
flowchart LR
    N1(("1 | b = −5"))
    N2(("2 | b = −3"))
    N3(("3 | b = −6"))
    N4(("4 | b = 4"))
    N5(("5 | b = 4"))
    N6(("6 | b = 6"))
    N1 -- "(8,12)" --> N2
    N1 -- "(8,5)" --> N3
    N2 -- "(4,11)" --> N3
    N2 -- "(3,5)" --> N4
    N2 -- "(4,11)" --> N6
    N3 -- "(8,11)" --> N4
    N3 -- "(9,8)" --> N5
    N3 -- "(7,8)" --> N6
    N4 -- "(4,12)" --> N6
    N5 -- "(8,4)" --> N6
```

| Arco | (1,2) | (1,3) | (2,3) | (2,4) | (2,6) | (3,4) | (3,5) | (3,6) | (4,6) | (5,6) |
|---|---|---|---|---|---|---|---|---|---|---|
| Costo | 8 | 8 | 4 | 3 | 4 | 8 | 9 | 7 | 4 | 8 |
| Capacità | 12 | 5 | 11 | 5 | 11 | 11 | 8 | 8 | 12 | 4 |

Scegliendo come albero di copertura $T = \{(1,2), (2,3), (3,4), (3,5), (4,6)\}$, l'arco $(1,3)$ come arco di $U$ ed i rimanenti in $L$, il flusso è ottimo? Se no, eseguire due passi del simplesso su reti indicando se flussi e potenziali sono degeneri.

## Esercizio 2

Considerare la rete dell'esercizio 1.

a) Determinare e disegnare l'albero dei cammini di costo minimo di radice 1 tramite Dijkstra. Scrivere la soluzione in termini di flusso su reti.

b) Considerato il problema del flusso massimo, fare un passo del simplesso partendo dal flusso $x = (5, 4, 0, 5, 0, 0, 4, 0, 5, 4, 9)$, se possibile. Trovare, con l'algoritmo FFEK, il taglio da 1 a 6 di capacità minima.

## Esercizio 3

Sia data $f(x_1, x_2) = -x_1 + 3x_2^2$ sull'insieme
$$D = \{x \in \mathbb{R}^2 :\ x_1^2 + x_2^2 - 4 \le 0,\ \ 4x_1 + x_2^2 - 4 \le 0\}.$$
Il dominio è regolare? Il problema è convesso o concavo? Le soluzioni del sistema LKKT sono $(1,0)$, $(-2,0)$, $(0,2)$, $(0,-2)$, $\left(-\frac16, \frac{\sqrt{143}}{6}\right)$ e $\left(-\frac16, -\frac{\sqrt{143}}{6}\right)$. Calcolare i relativi moltiplicatori e classificare i punti. Trovare, se esistono, una direzione di ascesa ed una di discesa nel punto $(-2, 0)$.

## Esercizio 4

$$\min_{x \in P}\ -2x_1^2 - 10x_1x_2 + 4x_1 + 10x_2 \qquad P: \begin{cases} -x_1 - 2x_2 \le -3 & (1)\\ -4x_1 + 3x_2 \le -1 & (2)\\ 3x_1 - 2x_2 \le 9 & (3)\\ 2x_1 + x_2 \le 13 & (4)\end{cases}$$

Partendo dal punto iniziale $(5/3, 2/3)$ fare un passo del metodo del gradiente proiettato ed un passo del metodo di Frank-Wolfe e confrontarli. Il punto $(4,5)$ è la soluzione ottima?

---

# Soluzioni

## Esercizio 1

### Flusso e potenziale di base

$T = \{(1,2),\ (2,3),\ (3,4),\ (3,5),\ (4,6)\}$, $U = \{(1,3)\}$, $L = \{(2,4),\ (2,6),\ (3,6),\ (5,6)\}$.

**Flusso (visita posticipata per foglie).** Archi di $L$ a 0, arco di $U$ alla portata: $x_{13} = 5$. Le foglie dell'albero sono 1, 5, 6:

| Foglia | Bilancio (entrante $-$ uscente $= b_i$) | Arco di $T$ |
|---|---|---|
| 1 | $-x_{12} - x_{13} = -x_{12} - 5 = -5$ | $x_{12} = 0$ |
| 5 | $x_{35} = 4$ | $x_{35} = 4$ |
| 6 | $x_{46} = 6$ | $x_{46} = 6$ |
| 2 | $x_{12} - x_{23} = 0 - x_{23} = -3$ | $x_{23} = 3$ |
| 4 | $x_{34} - x_{46} = x_{34} - 6 = 4$ | $x_{34} = 10$ |

(controllo sul nodo 3: $x_{13} + x_{23} - x_{34} - x_{35} = 5 + 3 - 10 - 4 = -6$ ✓)

**Potenziali nodali (visita anticipata dalla radice 1).** Tutti gli archi di $T$ si percorrono nel loro verso:

| Arco di $T$ | verso di percorrenza | Potenziale |
|---|---|---|
| (1,2) | concorde | $\pi_2 = \pi_1 + 8 = 8$ |
| (2,3) | concorde | $\pi_3 = \pi_2 + 4 = 12$ |
| (3,4) | concorde | $\pi_4 = \pi_3 + 8 = 20$ |
| (3,5) | concorde | $\pi_5 = \pi_3 + 9 = 21$ |
| (4,6) | concorde | $\pi_6 = \pi_4 + 4 = 24$ |

**Test di Bellman sugli archi fuori base:**

| Arco | Insieme | $c^\pi_{ij} = c_{ij} + \pi_i - \pi_j$ | Bellman |
|---|---|---|---|
| (1,3) | $U$ | $8 + 0 - 12 = -4$ | ok |
| (2,4) | $L$ | $3 + 8 - 20 = -9$ | violata |
| (2,6) | $L$ | $4 + 8 - 24 = -12$ | violata |
| (3,6) | $L$ | $7 + 12 - 24 = -5$ | violata |
| (5,6) | $L$ | $8 + 21 - 24 = 5$ | ok |

| Vettore | Archi di $T$ | Archi di $U$ | Ammissibile | Degenere | Ottimo |
|---|---|---|---|---|---|
| $x = (0, 5, 3, 0, 0, 10, 4, 0, 6, 0)$ | (1,2) (2,3) (3,4) (3,5) (4,6) | (1,3) | SI | **SI** | NO |
| $\pi = (0, 8, 12, 20, 21, 24)$ | (1,2) (2,3) (3,4) (3,5) (4,6) | (1,3) | NO | **NO** | NO |

- Il flusso è **ammissibile** ($0 \le x_T \le u_T$: $x_{23} = 3 \le 11$, $x_{34} = 10 \le 11$, $x_{35} = 4 \le 8$, $x_{46} = 6 \le 12$) e **degenere**, perché $(1,2) \in T$ ha $x_{12} = 0$.
- Il potenziale **non è degenere** (nessun arco di $L$ o $U$ ha $c^\pi = 0$) e **non è ammissibile** (Bellman violata su $(2,4)$, $(2,6)$, $(3,6)$).
- Il flusso **non è ottimo**: essendo degenere, la violazione di Bellman da sola non basterebbe a dirlo, ma il passo seguente ha $\vartheta = 3 > 0$ e abbassa il costo, quindi $x$ non è ottimo. Costo: $c^T\bar x = 40 + 12 + 80 + 36 + 24 = 192$.

### Due passi del simplesso

| | passo 1 | passo 2 |
|---|---|---|
| Archi di $T$ | (1,2) (2,3) (3,4) (3,5) (4,6) | (1,2) (2,4) (3,4) (3,5) (4,6) |
| Archi di $U$ | (1,3) | (1,3) |
| $x$ | $(0, 5, 3, 0, 0, 10, 4, 0, 6, 0)$ | $(0, 5, 0, 3, 0, 7, 4, 0, 6, 0)$ |
| costo di $x$ | 192 | 165 |
| $\pi$ | $(0, 8, 12, 20, 21, 24)$ | $(0, 8, 3, 11, 12, 15)$ |
| flusso degenere? | SI ($x_{12} = 0$) | SI ($x_{12} = 0$) |
| potenziale degenere? | NO | NO |
| $k$ (arco entrante) | (2,4) | (1,3) |
| $\vartheta^+$ (archi concordi) | 5 | 2 |
| $\vartheta^-$ (archi discordi) | 3 | 5 |
| $h$ (arco uscente) | (2,3) | (2,4) |

**Passo 1, caso 1 ($k \in L$), $\vartheta = \vartheta^-$ (un arco si svuota).**
- Entra $k = (2,4) \in L$, il primo violatore in ordine lessicografico, con $c^\pi_{24} = -9 < 0$.
- Ciclo concorde a $(2,4)$: $2 \to 4 \to 3 \to 2$. $C^+ = \{(2,4)\}$, $C^- = \{(3,4),\ (2,3)\}$.
- $\vartheta^+ = u_{24} - x_{24} = 5 - 0 = 5$; $\vartheta^- = \min\{x_{34}, x_{23}\} = \min\{10, 3\} = 3$; $\vartheta = 3$.
- Esce $h = (2,3)$, che si svuota e va in $L$.
- $x(\vartheta)$: $x_{24} = 0 + 3$, $x_{34} = 10 - 3$, $x_{23} = 3 - 3$.
- Convenienza: $c^Tx(\vartheta) = 192 + 3 \cdot (-9) = 165$.

**Nuova base:** $T = \{(1,2), (2,4), (3,4), (3,5), (4,6)\}$, $U = \{(1,3)\}$. Flusso $x = (0, 5, 0, 3, 0, 7, 4, 0, 6, 0)$: ancora **degenere** ($x_{12} = 0$).

Potenziali: il nodo 4 ora è appeso a 2 e il nodo 3 a 4 (arco $(3,4)$ percorso al contrario).

| Arco di $T$ | verso di percorrenza | Potenziale |
|---|---|---|
| (1,2) | concorde | $\pi_2 = 0 + 8 = 8$ |
| (2,4) | concorde | $\pi_4 = 8 + 3 = 11$ |
| (3,4) | discorde | $\pi_3 = \pi_4 - 8 = 3$ |
| (3,5) | concorde | $\pi_5 = 3 + 9 = 12$ |
| (4,6) | concorde | $\pi_6 = 11 + 4 = 15$ |

| Arco | Insieme | $c^\pi_{ij}$ | Bellman |
|---|---|---|---|
| (1,3) | $U$ | $8 + 0 - 3 = 5$ | violata ($> 0$ su $U$) |
| (2,3) | $L$ | $4 + 8 - 3 = 9$ | ok |
| (2,6) | $L$ | $4 + 8 - 15 = -3$ | violata |
| (3,6) | $L$ | $7 + 3 - 15 = -5$ | violata |
| (5,6) | $L$ | $8 + 12 - 15 = 5$ | ok |

Potenziale **non degenere** (nessun $c^\pi = 0$ fuori base), non ammissibile.

**Passo 2, caso 2 ($k \in U$), $\vartheta = \vartheta^+$ (un arco si satura).**
- Entra $k = (1,3) \in U$, il primo violatore, con $c^\pi_{13} = 5 > 0$.
- Ciclo discorde a $(1,3)$ (si percorre da 3 verso 1): $3 \to 1 \to 2 \to 4 \to 3$. $C^+ = \{(1,2),\ (2,4)\}$, $C^- = \{(1,3),\ (3,4)\}$.
- $\vartheta^+ = \min\{u_{12} - x_{12},\ u_{24} - x_{24}\} = \min\{12 - 0,\ 5 - 3\} = 2$; $\vartheta^- = \min\{x_{13}, x_{34}\} = \min\{5, 7\} = 5$; $\vartheta = 2$.
- Esce $h = (2,4)$, che si satura e va in $U$; $(1,3)$ passa da $U$ a $T$.
- $x(\vartheta)$: $x_{12} = 0 + 2$, $x_{24} = 3 + 2$, $x_{13} = 5 - 2$, $x_{34} = 7 - 2$.
- Convenienza: $c^Tx(\vartheta) = 165 - 2 \cdot 5 = 155$.

**Dopo due passi:** $T = \{(1,2), (1,3), (3,4), (3,5), (4,6)\}$, $U = \{(2,4)\}$, $L = \{(2,3), (2,6), (3,6), (5,6)\}$,
$$x = (2,\ 3,\ 0,\ 5,\ 0,\ 5,\ 4,\ 0,\ 6,\ 0) \qquad \text{costo } 155 \qquad \pi = (0,\ 8,\ 8,\ 16,\ 17,\ 20)$$
Ora il flusso **non è più degenere** ($0 < x_T < u_T$ su tutti gli archi di $T$); il potenziale non è degenere ma non è ancora ammissibile: $(2,6) \in L$ ha $c^\pi = 4 + 8 - 20 = -8$ e $(3,6) \in L$ ha $c^\pi = -5$.

> [!tip] Controllo
> Continuando, l'algoritmo si ferma dopo altri 3 passi con $x = (5, 0, 0, 4, 4, 0, 4, 2, 0, 0)$, costo **118**, e $\pi = (0, 8, 5, 11, 14, 12)$ (verificato al computer).

---

## Esercizio 2

### a) Albero dei cammini minimi con Dijkstra

A ogni iterazione si estrae da $Q$ il nodo con $\pi_i$ minimo e si controlla la sua stella uscente: se $\pi_j > \pi_i + c_{ij}$ si aggiorna $\pi_j = \pi_i + c_{ij}$, $p_j = i$.

Partenza: $\pi = (0, +\infty, \dots, +\infty)$, $p = (0, -1, \dots, -1)$, $Q = \{1\}$.

| | iter 1 | iter 2 | iter 3 | iter 4 | iter 5 | iter 6 |
|---|---|---|---|---|---|---|
| nodo visitato | 1 | 2 | 3 | 4 | 6 | 5 |
| nodo 2: $\pi$, $p$ | 8, 1 | 8, 1 | 8, 1 | 8, 1 | 8, 1 | 8, 1 |
| nodo 3: $\pi$, $p$ | 8, 1 | 8, 1 | 8, 1 | 8, 1 | 8, 1 | 8, 1 |
| nodo 4: $\pi$, $p$ | $+\infty$, −1 | 11, 2 | 11, 2 | 11, 2 | 11, 2 | 11, 2 |
| nodo 5: $\pi$, $p$ | $+\infty$, −1 | $+\infty$, −1 | 17, 3 | 17, 3 | 17, 3 | 17, 3 |
| nodo 6: $\pi$, $p$ | $+\infty$, −1 | 12, 2 | 12, 2 | 12, 2 | 12, 2 | 12, 2 |
| insieme $Q$ | 2, 3 | 3, 4, 6 | 4, 5, 6 | 5, 6 | 5 | $\emptyset$ |

- iter 1 (da 1): $\pi_2 = 0 + 8$, $\pi_3 = 0 + 8$.
- iter 2: parità tra 2 e 3 (entrambi 8), estraggo 2. Da 2: $\pi_3 = 8 \le 8 + 4$ (niente), $\pi_4 = 8 + 3 = 11$, $\pi_6 = 8 + 4 = 12$.
- iter 3 (da 3): $\pi_4 = 11 \le 8 + 8$, $\pi_5 = 8 + 9 = 17$, $\pi_6 = 12 \le 8 + 7$.
- iter 4 (da 4): $\pi_6 = 12 \le 11 + 4$.
- iter 5: estraggo 6 ($12 < 17$), non ha archi uscenti.
- iter 6 (da 5): $\pi_6 = 12 \le 17 + 8$.

(Estraendo 3 prima di 2 nella parità il risultato finale non cambia.)

Dal vettore dei predecessori $p = (0, 1, 1, 2, 3, 2)$:

$$T = \{(1,2),\ (1,3),\ (2,4),\ (2,6),\ (3,5)\} \qquad \pi = (0,\ 8,\ 8,\ 11,\ 17,\ 12)$$

```mermaid
flowchart LR
    A1(("1 | b=−5")) -- "8" --> A2(("2 | b=1"))
    A1 -- "8" --> A3(("3 | b=1"))
    A2 -- "3" --> A4(("4 | b=1"))
    A2 -- "4" --> A6(("6 | b=1"))
    A3 -- "9" --> A5(("5 | b=1"))
```

**Soluzione in termini di flusso.** È il problema $\min\ c^Tx$, $Ex = b$, $x \ge 0$ con $b_1 = -(n-1) = -5$ e $b_i = 1$ per $i \ne 1$. Visita posticipata per foglie sull'albero: le foglie 4, 5, 6 prendono 1 unità ciascuna ($x_{24} = x_{35} = x_{26} = 1$), poi il nodo 2 fa passare $1 + 1 + 1 = 3$ unità ($x_{12} = 3$) e il nodo 3 ne fa passare $1 + 1 = 2$ ($x_{13} = 2$):

$$\bar x = (3,\ 2,\ 0,\ 1,\ 1,\ 0,\ 1,\ 0,\ 0,\ 0)$$

Costo $24 + 16 + 3 + 4 + 9 = 56 = \pi_2 + \dots + \pi_6 = 8 + 8 + 11 + 17 + 12$. I $\pi$ di Dijkstra sono i potenziali nodali di questa base e soddisfano Bellman su tutti gli archi fuori dall'albero (per esempio $c^\pi_{23} = 4 + 8 - 8 = 4$, $c^\pi_{34} = 8 + 8 - 11 = 5$, $c^\pi_{36} = 7 + 8 - 12 = 3$, $c^\pi_{46} = 4 + 11 - 12 = 3$, $c^\pi_{56} = 8 + 17 - 12 = 13$), quindi la base è ottima.

### b) Flusso massimo da 1 a 6

**Modello.** Si aggiunge l'arco fittizio $(6,1)$ con costo $-1$ e portata $M$ (grande); tutti gli altri archi hanno costo 0 e tutti i bilanci sono 0. Si risolve $\min\ -x_{61}$, cioè si massimizza $v = x_{61}$. L'undicesima componente del flusso dato è $x_{61}$.

**Il flusso dato.** $x = (5, 4, 0, 5, 0, 0, 4, 0, 5, 4 \mid 9)$ rispetta i bilanci (nodo 2: $5 = 5$; nodo 3: $4 = 4$; nodo 4: $5 = 5$; nodo 5: $4 = 4$) e ha valore $v = x_{12} + x_{13} = 9 = x_{46} + x_{56} = x_{61}$. Classifico gli archi:

| | archi |
|---|---|
| $0 < x_{ij} < u_{ij}$ (devono stare in $T$) | (1,2) 5/12, (1,3) 4/5, (3,5) 4/8, (4,6) 5/12, (6,1) 9/$M$ |
| $x_{ij} = u_{ij}$ (in $U$) | (2,4) 5/5, (5,6) 4/4 |
| $x_{ij} = 0$ (in $L$) | (2,3), (2,6), (3,4), (3,6) |

Gli archi "interni" sono esattamente $n - 1 = 5$ e formano un albero di copertura ($1-2$, $1-3$, $3-5$, $1-6$, $6-4$). Quindi $x$ è un **flusso di base, ammissibile e non degenere**, con una sola base possibile, e il passo **si può fare**:

$T = \{(1,2),\ (1,3),\ (3,5),\ (4,6),\ (6,1)\}$, $U = \{(2,4),\ (5,6)\}$, $L = \{(2,3),\ (2,6),\ (3,4),\ (3,6)\}$

**Potenziali nodali (visita anticipata da 1).** Archi veri a costo nullo: $\pi_2 = \pi_3 = \pi_5 = 0$. Arco fittizio percorso al contrario: $\pi_6 = \pi_1 - c_{61} = 0 - (-1) = 1$; poi $(4,6)$ al contrario: $\pi_4 = \pi_6 - c_{46} = 1$.

$$\pi = (0,\ 0,\ 0,\ 1,\ 0,\ 1)$$

I nodi con $\pi = 0$ formano $N_s = \{1, 2, 3, 5\}$, quelli con $\pi = 1$ formano $N_t = \{4, 6\}$: il potenziale "propone" questo taglio, di capacità $u_{24} + u_{26} + u_{34} + u_{36} + u_{56} = 5 + 11 + 11 + 8 + 4 = 39 > 9$, quindi non siamo all'ottimo.

| Arco | Insieme | $c^\pi_{ij} = \pi_i - \pi_j$ | Bellman |
|---|---|---|---|
| (2,3) | $L$ | $0 - 0 = 0$ | ok (**potenziale degenere**) |
| (2,4) | $U$ | $0 - 1 = -1$ | ok |
| (2,6) | $L$ | $0 - 1 = -1$ | **violata** (prima) |
| (3,4) | $L$ | $0 - 1 = -1$ | violata |
| (3,6) | $L$ | $0 - 1 = -1$ | violata |
| (5,6) | $U$ | $0 - 1 = -1$ | ok |

| | passo 1 |
|---|---|
| Archi di $T$ | (1,2) (1,3) (3,5) (4,6) (6,1) |
| Archi di $U$ | (2,4) (5,6) |
| $x$ | $(5, 4, 0, 5, 0, 0, 4, 0, 5, 4 \mid 9)$, $v = 9$ |
| $\pi$ | $(0, 0, 0, 1, 0, 1)$ |
| $k$ (arco entrante) | (2,6) |
| $\vartheta^+$ (archi concordi) | 7 |
| $\vartheta^-$ (archi discordi) | $+\infty$ (nessun arco discorde) |
| $h$ (arco uscente) | (1,2) |

- Entra $k = (2,6) \in L$ (caso 1).
- Ciclo concorde a $(2,6)$: $2 \to 6 \to 1 \to 2$. $C^+ = \{(2,6),\ (6,1),\ (1,2)\}$, $C^- = \emptyset$.
- $\vartheta^+ = \min\{11 - 0,\ M - 9,\ 12 - 5\} = 7$, $\vartheta^- = +\infty$, quindi $\vartheta = 7$.
- Esce $(1,2)$, che si satura e va in $U$.
- Convenienza: $-v$ passa da $-9$ a $-9 + 7 \cdot (-1) = -16$, cioè **$v = 16$**.

$$x = (12,\ 4,\ 0,\ 5,\ 7,\ 0,\ 4,\ 0,\ 5,\ 4 \mid 16) \qquad v = 16$$

(Nuova base $T = \{(1,3), (2,6), (3,5), (4,6), (6,1)\}$, $U = \{(1,2), (2,4), (5,6)\}$, $\pi = (0, 1, 0, 1, 0, 1)$. Bellman è ancora violata da $(3,4)$ e $(3,6)$: un altro passo con $k = (3,4)$ e ciclo $3 \to 4 \to 6 \to 1 \to 3$ darebbe $\vartheta = u_{13} - x_{13} = 1$ e $v = 17$, il massimo.)

**FFEK.** Si parte dal flusso dato ($v = 9$). Portate residue $r_{ij} = u_{ij} - x_{ij}$ sugli archi e $r_{ji} = x_{ij}$ sugli archi inversi. Il cammino aumentante si cerca con una visita in ampiezza da 1 (FIFO, stelle in ordine lessicografico): è il cammino con il minor numero di archi.

| cammino aumentante | $\delta$ | $x$ | $v$ |
|---|---|---|---|
| 1-2-6 | 7 | $(12, 4, 0, 5, 7, 0, 4, 0, 5, 4)$ | 16 |
| 1-3-6 | 1 | $(12, 5, 0, 5, 7, 0, 4, 1, 5, 4)$ | 17 |

- Ricerca 1: da 1, $r_{12} = 7$ ($p_2 = 1$), $r_{13} = 1$ ($p_3 = 1$). Estraggo 2: $r_{24} = 0$, $r_{26} = 11 > 0$, raggiungo 6. Cammino $1 \to 2 \to 6$, $\delta = \min\{7, 11\} = 7$ (è proprio il passo del simplesso fatto sopra).
- Ricerca 2: da 1, $r_{12} = 0$, $r_{13} = 1$ ($p_3 = 1$). Estraggo 3: $r_{34} = 11$, $r_{35} = 4$, $r_{36} = 8$, raggiungo 6. Cammino $1 \to 3 \to 6$, $\delta = \min\{1, 8\} = 1$.
- Ricerca 3: da 1, $r_{12} = 0$, $r_{13} = 0$, e in 1 non entra nessun arco (niente archi inversi). $Q = \emptyset$: non ci sono cammini aumentanti, STOP.

**Taglio di capacità minima:** $N_s = \{1\}$ (i nodi raggiunti dall'ultima visita), $N_t = \{2, 3, 4, 5, 6\}$, con
$$u(N_s, N_t) = u_{12} + u_{13} = 12 + 5 = 17 = v$$
Valore del flusso massimo uguale alla capacità del taglio: entrambi sono ottimi.

> [!note] Se si parte dal flusso nullo
> | cammino aumentante | $\delta$ | $x$ | $v$ |
> |---|---|---|---|
> | 1-2-6 | 11 | $(11, 0, 0, 0, 11, 0, 0, 0, 0, 0)$ | 11 |
> | 1-3-6 | 5 | $(11, 5, 0, 0, 11, 0, 0, 5, 0, 0)$ | 16 |
> | 1-2-3-6 | 1 | $(12, 5, 1, 0, 11, 0, 0, 6, 0, 0)$ | 17 |
>
> Nella terza ricerca $(1,3)$ e $(2,6)$ sono saturi: da 2 si raggiungono 3 e 4, e da 3 si arriva a 6 ($r_{36} = 3$). Il taglio finale è lo stesso: $N_s = \{1\}$, capacità 17.

---

## Esercizio 3

$f(x) = -x_1 + 3x_2^2$, $g_1(x) = x_1^2 + x_2^2 - 4 \le 0$ (cerchio di raggio 2), $g_2(x) = 4x_1 + x_2^2 - 4 \le 0$ (a sinistra della parabola $x_1 = 1 - x_2^2/4$).

$$\nabla f = (-1,\ 6x_2), \qquad \nabla g_1 = (2x_1,\ 2x_2), \qquad \nabla g_2 = (4,\ 2x_2)$$
$$H_f = \begin{pmatrix} 0 & 0 \\ 0 & 6 \end{pmatrix}, \qquad H_{g_1} = \begin{pmatrix} 2 & 0 \\ 0 & 2 \end{pmatrix}, \qquad H_{g_2} = \begin{pmatrix} 0 & 0 \\ 0 & 2 \end{pmatrix}$$

**Il dominio è regolare?** Sì. $g_1$ e $g_2$ sono convesse (hessiane semidefinite positive) e il punto $(0,0)$ le soddisfa in senso stretto ($g_1 = -4 < 0$, $g_2 = -4 < 0$): vale la condizione di Slater, quindi $D$ è regolare (qualificato). In più $D$ è convesso, chiuso e limitato (sta nel cerchio), quindi compatto: per Weierstrass esistono sia il massimo sia il minimo globale.

(Si può controllare anche punto per punto: nei punti con un solo vincolo attivo il gradiente non è nullo, e in $(0, \pm 2)$, dove sono attivi entrambi, $\nabla g_1 = (0, \pm 4)$ e $\nabla g_2 = (4, \pm 4)$ sono linearmente indipendenti.)

**Il problema è convesso o concavo?** $H_f$ è semidefinita positiva, quindi $f$ è **convessa** (non concava). Con $D$ convesso:
- il problema di **minimo è convesso**: ogni soluzione LKKT con $\lambda \ge 0$ è un minimo globale;
- il problema di massimo **non è concavo** ($f$ non è concava): per i massimi servono le condizioni del secondo ordine e il confronto dei valori.

**Moltiplicatori.** Lagrangiana $L = f + \lambda_1 g_1 + \lambda_2 g_2$, sistema $\nabla_x L = 0$:
$$\begin{cases} -1 + 2\lambda_1 x_1 + 4\lambda_2 = 0 \\ 6x_2 + 2\lambda_1 x_2 + 2\lambda_2 x_2 = 0 \end{cases}$$
Non ci sono vincoli di uguaglianza, quindi niente $\mu$.

| $x$ | vincoli attivi | $\lambda$ | $f(x)$ | Max globale | Max locale | Min globale | Min locale | Sella |
|---|---|---|---|---|---|---|---|---|
| $(1, 0)$ | $g_2$ | $\left(0,\ \tfrac14\right)$ | $-1$ | NO | NO | **SI** | **SI** | NO |
| $(-2, 0)$ | $g_1$ | $\left(-\tfrac14,\ 0\right)$ | $2$ | NO | NO | NO | NO | **SI** |
| $(0, 2)$ | $g_1, g_2$ | $\left(-\tfrac{13}4,\ \tfrac14\right)$ | $12$ | NO | NO | NO | NO | **SI** |
| $(0, -2)$ | $g_1, g_2$ | $\left(-\tfrac{13}4,\ \tfrac14\right)$ | $12$ | NO | NO | NO | NO | **SI** |
| $\left(-\tfrac16,\ \tfrac{\sqrt{143}}6\right)$ | $g_1$ | $(-3,\ 0)$ | $\tfrac{145}{12}$ | **SI** | **SI** | NO | NO | NO |
| $\left(-\tfrac16,\ -\tfrac{\sqrt{143}}6\right)$ | $g_1$ | $(-3,\ 0)$ | $\tfrac{145}{12}$ | **SI** | **SI** | NO | NO | NO |

**Calcoli.**

- $(1,0)$: $g_1 = -3 < 0$, quindi $\lambda_1 = 0$; $g_2 = 0$. Prima equazione: $-1 + 4\lambda_2 = 0 \Rightarrow \lambda_2 = \frac14 \ge 0$. Il problema di minimo è convesso, quindi è il **minimo globale** ($f = -1$). (Anche col secondo ordine: $H_{xx}L = H_f + \frac14 H_{g_2} = \mathrm{diag}(0, \frac{13}2)$, cono critico $\{d : 4d_1 = 0\}$, e $d^T H_{xx}L\, d = \frac{13}2 d_2^2 > 0$.)
- $(-2,0)$: $g_1 = 0$, $g_2 = -12 < 0$, quindi $\lambda_2 = 0$. Prima equazione: $-1 - 4\lambda_1 = 0 \Rightarrow \lambda_1 = -\frac14 \le 0$: può essere solo un massimo. Hessiana della Lagrangiana:
  $$H_{xx}L = H_f - \tfrac14 H_{g_1} = \begin{pmatrix} -\frac12 & 0 \\ 0 & \frac{11}2 \end{pmatrix}$$
  Cono critico ($\lambda_1 \ne 0$): $\nabla g_1 \cdot d = -4d_1 = 0$, cioè $d = (0, d_2)$. Lì $d^T H_{xx}L\, d = \frac{11}2 d_2^2 > 0$: la condizione necessaria del secondo ordine per il massimo ($\le 0$ sul cono critico) **fallisce**, quindi non è un massimo; non è un minimo perché $\lambda_1 < 0$ (e il moltiplicatore è unico). È una **sella**.
- $(0, \pm 2)$: entrambi i vincoli attivi ($0 + 4 - 4 = 0$ e $0 + 4 - 4 = 0$). Prima equazione: $-1 + 4\lambda_2 = 0 \Rightarrow \lambda_2 = \frac14$. Seconda: $\pm 2(6 + 2\lambda_1 + 2\lambda_2) = 0 \Rightarrow 6 + 2\lambda_1 + \frac12 = 0 \Rightarrow \lambda_1 = -\frac{13}4$. **Moltiplicatori discordi**: né minimo né massimo, **sella**. Infatti, in $(0, 2)$: lungo la parabola $x_1 = 1 - x_2^2/4$ si ha $f = -1 + \frac{13}4 x_2^2$, che scende quando $x_2 < 2$ (discesa); lungo la circonferenza, verso $\left(-\frac16, \frac{\sqrt{143}}6\right)$, $f$ sale da 12 a $\frac{145}{12}$ (ascesa).
- $\left(-\frac16, \pm\frac{\sqrt{143}}6\right)$: $g_1 = \frac1{36} + \frac{143}{36} - 4 = 0$, $g_2 = -\frac23 + \frac{143}{36} - 4 = -\frac{25}{36} < 0$, quindi $\lambda_2 = 0$. Seconda equazione con $x_2 \ne 0$: $6 + 2\lambda_1 = 0 \Rightarrow \lambda_1 = -3$; prima: $-1 + 2(-3)(-\frac16) = 0$ ✓. $\lambda \le 0$: candidato massimo. $H_{xx}L = H_f - 3H_{g_1} = \mathrm{diag}(-6, 0)$; cono critico $\nabla g_1 \cdot d = -\frac13 d_1 \pm \frac{\sqrt{143}}3 d_2 = 0$, cioè $d_1 = \pm\sqrt{143}\, d_2$, e $d^TH_{xx}L\,d = -6 \cdot 143\, d_2^2 < 0$ per $d \ne 0$: **massimo locale** (condizione sufficiente). È anche **globale**: il massimo globale esiste (Weierstrass), è una soluzione LKKT (dominio regolare), e tra tutte $\frac{145}{12} \approx 12.08$ è il valore più alto ($> 12 > 2 > -1$).

**Direzioni di ascesa e di discesa in $(-2, 0)$.** $\nabla f(-2,0) = (-1, 0)$.
- Una direzione $d$ è ammissibile (si resta in $D$ muovendosi in linea retta) se $\nabla g_1 \cdot d = -4d_1 < 0$, cioè $d_1 > 0$ (con $d_1 = 0$ si esce dal cerchio: $(-2, t)$ ha $4 + t^2 > 4$).
- **Discesa:** serve $\nabla f \cdot d = -d_1 < 0$, cioè $d_1 > 0$: per esempio $d = (1, 0)$, che è ammissibile (si entra nel cerchio e $f = -x_1$ cala).
- **Ascesa:** servirebbe $\nabla f \cdot d = -d_1 > 0$, cioè $d_1 < 0$, che porta fuori da $D$. Quindi **non esistono direzioni (rettilinee) ammissibili di ascesa**. Si sale solo muovendosi **lungo la circonferenza**: $x = (-2\cos t,\ 2\sin t)$ dà $f = 2\cos t + 12\sin^2 t \approx 2 + 11t^2$, che cresce. Per questo il punto è una sella e non un massimo locale, anche se nessuna direzione rettilinea ammissibile è di ascesa.

---

## Esercizio 4

$$f(x) = -2x_1^2 - 10x_1x_2 + 4x_1 + 10x_2, \qquad \nabla f(x) = (-4x_1 - 10x_2 + 4,\ \ -10x_1 + 10), \qquad H_f = \begin{pmatrix} -4 & -10 \\ -10 & 0 \end{pmatrix}$$

$\det H_f = -100 < 0$: $H_f$ è indefinita, $f$ non è né convessa né concava. Quindi entrambi i metodi garantiscono solo la convergenza a un punto stazionario, non a un minimo globale.

**Punto iniziale** $x^0 = \left(\frac53, \frac23\right)$: vincolo (1) attivo ($-\frac53 - \frac43 = -3$), gli altri no ($-\frac{14}3 < -1$, $\frac{11}3 < 9$, $4 < 13$). $f(x^0) = -\frac{10}3$.
$$\nabla f(x^0) = \left(-\tfrac{20}3 - \tfrac{20}3 + 4,\ -\tfrac{50}3 + 10\right) = \left(-\tfrac{28}3,\ -\tfrac{20}3\right)$$

### Gradiente proiettato (problema di minimo: $d = -H\nabla f$, $t \in \arg\min \varphi$)

| Punto | Matrice $M$ | Matrice $H$ | Direzione | Max spostamento possibile | Passo | Nuovo punto |
|---|---|---|---|---|---|---|
| $\left(\frac53, \frac23\right)$ | $(-1,\ -2)$ | $\begin{pmatrix} \frac45 & -\frac25 \\ -\frac25 & \frac15 \end{pmatrix}$ | $\left(\frac{24}5,\ -\frac{12}5\right)$ | $\frac5{18}$ | $\frac5{24}$ | $\left(\frac83,\ \frac16\right)$ |

- $M = A_1 = (-1, -2)$, $MM^T = 5$, $H = I - M^T(MM^T)^{-1}M = I - \frac15\begin{pmatrix} 1 & 2 \\ 2 & 4 \end{pmatrix} = \begin{pmatrix} \frac45 & -\frac25 \\ -\frac25 & \frac15 \end{pmatrix}$.
- $d = -H\nabla f(x^0) = H\left(\frac{28}3, \frac{20}3\right) = \left(\frac{112 - 40}{15},\ \frac{-56 + 20}{15}\right) = \left(\frac{24}5,\ -\frac{12}5\right) \ne 0$.
- Max spostamento $\hat t = \min\left\{\frac{b_i - A_ix^0}{A_id} : A_id > 0\right\}$: $A_1d = 0$, $A_2d = -\frac{132}5 < 0$, $A_3d = \frac{72}5 + \frac{24}5 = \frac{96}5$ con $\frac{16/3}{96/5} = \frac5{18}$, $A_4d = \frac{48}5 - \frac{12}5 = \frac{36}5$ con $\frac{9}{36/5} = \frac54$. Quindi $\hat t = \frac5{18}$ (si fermerebbe sul vincolo 3).
- $\varphi(t) = f(x^0 + td) = \frac{1728}{25}t^2 - \frac{144}5 t - \frac{10}3$, convessa. $\varphi'(t) = 0 \Rightarrow t = \frac{144/5}{2 \cdot 1728/25} = \frac5{24} \in \left[0, \frac5{18}\right]$, quindi $t_0 = \frac5{24}$.
- $x^1 = \left(\frac53 + 1,\ \frac23 - \frac12\right) = \left(\frac83, \frac16\right)$, $f(x^1) = -\frac{19}3 \approx -6.33$.

### Frank-Wolfe (problema di minimo: si minimizza il linearizzato)

| Punto | Funzione obiettivo problema linearizzato | Sol. ottima problema linearizzato | Direzione | Passo | Nuovo punto |
|---|---|---|---|---|---|
| $\left(\frac53, \frac23\right)$ | $-\frac{28}3x_1 - \frac{20}3x_2$ | $(4,\ 5)$ | $\left(\frac73,\ \frac{13}3\right)$ | 1 | $(4,\ 5)$ |

- Problema linearizzato: $\min_{x \in P}\ \nabla f(x^0)^Tx = -\frac{28}3x_1 - \frac{20}3x_2$. Il minimo di una funzione lineare su un poliedro limitato sta su un vertice:

| Vertice | vincoli attivi | $-\frac{28}3x_1 - \frac{20}3x_2$ |
|---|---|---|
| $(1, 1)$ | (1), (2) | $-16$ |
| $(3, 0)$ | (1), (3) | $-28$ |
| $(5, 3)$ | (3), (4) | $-\frac{200}3$ |
| $(4, 5)$ | (2), (4) | $-\frac{212}3$ ← minimo |

- $y^0 = (4, 5)$, direzione $d = y^0 - x^0 = \left(\frac73, \frac{13}3\right)$ (di discesa: $\nabla f(x^0) \cdot d = -\frac{152}3 < 0$).
- $\varphi(t) = f(x^0 + td) = -112t^2 - \frac{152}3t - \frac{10}3$ su $[0, 1]$: è concava e decrescente, quindi il minimo è all'estremo $t = 1$ ($\varphi(0) = -\frac{10}3$, $\varphi(1) = -166$).
- $x^1 = (4, 5)$, $f(x^1) = -32 - 200 + 16 + 50 = -166$.

**Confronto.** Entrambi partono con una direzione di discesa, ma:
- il gradiente proiettato resta vicino al punto iniziale (si muove lungo il vincolo 1 e si ferma nel minimo della restrizione), arrivando a $f = -\frac{19}3 \approx -6.33$;
- Frank-Wolfe salta direttamente al vertice $(4,5)$ con $f = -166$, molto più in basso, perché lungo la sua direzione $f$ è concava e conviene andare fino in fondo.

Qui, a un passo, Frank-Wolfe fa molto meglio.

### Il punto $(4, 5)$ è ottimo?

Vincoli attivi in $(4,5)$: (2) ($-16 + 15 = -1$) e (4) ($8 + 5 = 13$). $\nabla f(4,5) = (-16 - 50 + 4,\ -40 + 10) = (-62,\ -30)$.

Con $M = \begin{pmatrix} -4 & 3 \\ 2 & 1 \end{pmatrix}$ (righe indipendenti) si ha $H = 0$ e $d = 0$: bisogna fare il test sui moltiplicatori. $\lambda = -(MM^T)^{-1}M\nabla f(4,5)$, cioè il sistema LKKT $\nabla f + \lambda_2 A_2 + \lambda_4 A_4 = 0$:
$$\begin{cases} -62 - 4\lambda_2 + 2\lambda_4 = 0 \\ -30 + 3\lambda_2 + \lambda_4 = 0 \end{cases} \quad\Rightarrow\quad \lambda_2 = -\tfrac15,\quad \lambda_4 = \tfrac{153}5$$

I moltiplicatori sono **discordi**: $(4,5)$ è soluzione di LKKT ma non con $\lambda \ge 0$, quindi **non è un minimo** (né locale né globale, i vincoli lineari sono sempre qualificati) e non è un massimo: è una **sella**. Non è la soluzione ottima.

Nel gradiente proiettato si toglierebbe da $M$ la riga del vincolo con $\lambda < 0$, cioè il (2), e ci si muoverebbe lungo il vincolo (4): su $x = (4 + s,\ 5 - 2s)$ si ha $f = -166 - 2s + 18s^2$, che scende per $s$ piccolo.

> [!tip] Controllo
> Il minimo globale (verificato al computer) è $x^* = \left(\frac{73}{18}, \frac{44}9\right)$ sul vincolo (4), con $f(x^*) = -\frac{2989}{18} \approx -166.06$ e moltiplicatore $\lambda_4 = \frac{275}9 \ge 0$. È appena più basso di $f(4,5) = -166$.
