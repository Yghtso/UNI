# Soluzioni Simulazione 2 (2° compitino)

Convenzioni come nella Simulazione 1 (corso Pappalardo). Flussi nell'ordine $(x_{12}, x_{13}, x_{23}, x_{24}, x_{26}, x_{34}, x_{35}, x_{36}, x_{46}, x_{56})$. Tutti i numeri sono controllati al computer.

---

## Esercizio 1

### Flusso e potenziale di base

$T = \{(1,3), (2,6), (3,4), (3,5), (5,6)\}$, $U = \{(3,6)\}$, $L = \{(1,2), (2,3), (2,4), (4,6)\}$.

**Flusso (visita posticipata per foglie).** $x_L = 0$, $x_{36} = 5$. Foglie dell'albero: 1, 2, 4.

| Nodo (foglia) | Bilancio | Arco di $T$ |
|---|---|---|
| 1 | $-x_{13} = -6$ | $x_{13} = 6$ |
| 2 | $-x_{26} = -2$ | $x_{26} = 2$ |
| 4 | $x_{34} = 6$ | $x_{34} = 6$ |
| 3 | $6 - 6 - x_{35} - 5 = -7$ | $x_{35} = 2$ |
| 5 | $2 - x_{56} = 2$ | $x_{56} = 0$ |

$x = (0, 6, 0, 0, 2, 6, 2, 5, 0, 0)$, costo $48 + 18 + 12 + 6 + 50 = 134$.

**Potenziali.** Il nodo 2 si raggiunge solo passando per 6, percorrendo $(2,6)$ al contrario:

| Arco di $T$ | verso | Potenziale |
|---|---|---|
| (1,3) | concorde | $\pi_3 = 0 + 8 = 8$ |
| (3,4) | concorde | $\pi_4 = 8 + 2 = 10$ |
| (3,5) | concorde | $\pi_5 = 8 + 3 = 11$ |
| (5,6) | concorde | $\pi_6 = 11 + 8 = 19$ |
| (2,6) | discorde | $\pi_2 = 19 - 9 = 10$ |

| Arco | Insieme | $c^\pi_{ij}$ | Bellman |
|---|---|---|---|
| (1,2) | $L$ | $8 + 0 - 10 = -2$ | **violata** |
| (2,3) | $L$ | $4 + 10 - 8 = 6$ | ok |
| (2,4) | $L$ | $4 + 10 - 10 = 4$ | ok |
| (3,6) | $U$ | $10 + 8 - 19 = -1$ | ok |
| (4,6) | $L$ | $2 + 10 - 19 = -7$ | **violata** |

| Vettore | Archi di $T$ | Archi di $U$ | Ammissibile | Degenere | Ottimo |
|---|---|---|---|---|---|
| $x = (0, 6, 0, 0, 2, 6, 2, 5, 0, 0)$ | (1,3) (2,6) (3,4) (3,5) (5,6) | (3,6) | SI | **SI** | NO |
| $\pi = (0, 10, 8, 10, 11, 19)$ | (1,3) (2,6) (3,4) (3,5) (5,6) | (3,6) | NO | NO | NO |

- Il flusso è **degenere**: $(5,6) \in T$ ha $x_{56} = 0$.
- Il potenziale **non è degenere** e non è ammissibile.
- **Tranello**: siccome il flusso è degenere, il fatto che questo $\pi$ violi Bellman *non basta* a dire che $x$ non è ottimo (potrebbe esistere un'altra base con lo stesso $x$ e un potenziale ammissibile). Lo si vede solo andando avanti: al passo 2 il costo scende a 129, quindi $x$ **non è ottimo**.

### Due passi del simplesso

| | passo 1 | passo 2 |
|---|---|---|
| Archi di $T$ | (1,3) (2,6) (3,4) (3,5) (5,6) | (1,2) (1,3) (2,6) (3,4) (3,5) |
| Archi di $U$ | (3,6) | (3,6) |
| $x$ | $(0, 6, 0, 0, 2, 6, 2, 5, 0, 0)$ | $(0, 6, 0, 0, 2, 6, 2, 5, 0, 0)$ |
| costo di $x$ | 134 | 134 |
| $\pi$ | $(0, 10, 8, 10, 11, 19)$ | $(0, 8, 8, 10, 11, 17)$ |
| flusso degenere? | SI | SI |
| potenziale degenere? | NO | NO |
| $k$ (arco entrante) | (1,2) | (3,6) |
| $\vartheta^+$ (archi concordi) | 9 | 9 |
| $\vartheta^-$ (archi discordi) | **0** | 5 |
| $h$ (arco uscente) | (5,6) | **(3,6)** |

**Passo 1: passo degenere ($\vartheta = 0$).**
- Entra $k = (1,2) \in L$ ($c^\pi_{12} = -2$, primo violatore).
- Ciclo concorde a $(1,2)$: $1 \to 2 \to 6 \to 5 \to 3 \to 1$. $C^+ = \{(1,2), (2,6)\}$, $C^- = \{(5,6), (3,5), (1,3)\}$.
- $\vartheta^+ = \min\{9 - 0,\ 11 - 2\} = 9$; $\vartheta^- = \min\{x_{56}, x_{35}, x_{13}\} = \min\{0, 2, 6\} = 0$; $\vartheta = 0$.
- Esce $h = (5,6)$ (vuoto, va in $L$). **Il flusso non cambia**, cambia solo la base (e quindi il potenziale). Costo invariato: $134 + 0 \cdot (-2) = 134$.

**Nuova base:** $T = \{(1,2), (1,3), (2,6), (3,4), (3,5)\}$, stesso $x$, ancora degenere ($x_{12} = 0$ in $T$).

| Arco di $T$ | verso | Potenziale |
|---|---|---|
| (1,2) | concorde | $\pi_2 = 0 + 8 = 8$ |
| (1,3) | concorde | $\pi_3 = 0 + 8 = 8$ |
| (2,6) | concorde | $\pi_6 = 8 + 9 = 17$ |
| (3,4) | concorde | $\pi_4 = 8 + 2 = 10$ |
| (3,5) | concorde | $\pi_5 = 8 + 3 = 11$ |

| Arco | Insieme | $c^\pi_{ij}$ | Bellman |
|---|---|---|---|
| (2,3) | $L$ | $4 + 8 - 8 = 4$ | ok |
| (2,4) | $L$ | $4 + 8 - 10 = 2$ | ok |
| (3,6) | $U$ | $10 + 8 - 17 = 1$ | **violata** ($>0$ su $U$) |
| (4,6) | $L$ | $2 + 10 - 17 = -5$ | violata |
| (5,6) | $L$ | $8 + 11 - 17 = 2$ | ok |

(Notare: $(3,6)$ prima rispettava Bellman e ora no. Cambiando base cambia il potenziale.)

**Passo 2: l'arco entrante è anche quello uscente.**
- Entra $k = (3,6) \in U$ ($c^\pi_{36} = 1$, viene prima di $(4,6)$ in ordine lessicografico), caso 2.
- Ciclo discorde a $(3,6)$ (da 6 verso 3): $6 \to 3 \to 1 \to 2 \to 6$. $C^+ = \{(1,2), (2,6)\}$, $C^- = \{(3,6), (1,3)\}$.
- $\vartheta^+ = \min\{9 - 0,\ 11 - 2\} = 9$; $\vartheta^- = \min\{x_{36}, x_{13}\} = \min\{5, 6\} = 5$; $\vartheta = 5$.
- Si blocca solo $(3,6)$ stesso: **$h = k = (3,6)$**, che passa direttamente da $U$ a $L$. L'albero $T$ non cambia, quindi nemmeno $\pi$.
- $x_{12} = 0 + 5$, $x_{26} = 2 + 5$, $x_{36} = 5 - 5$, $x_{13} = 6 - 5$. Convenienza: $134 - 5 \cdot 1 = 129$.

**Dopo due passi:** $T = \{(1,2), (1,3), (2,6), (3,4), (3,5)\}$, $U = \emptyset$,
$$x = (5,\ 1,\ 0,\ 0,\ 7,\ 6,\ 2,\ 0,\ 0,\ 0) \qquad \text{costo } 129 \qquad \pi = (0, 8, 8, 10, 11, 17)$$
Ora il flusso **non è degenere**; il potenziale è lo stesso di prima, non degenere e non ammissibile ($c^\pi_{46} = -5$).

> [!tip] Controllo
> Il passo successivo ($k = (4,6)$) ha una **parità** tra $(3,4)$ e $(4,6)$ ($\vartheta = 4$, esce $(3,4)$ per ordine lessicografico). L'ottimo, dopo 4 passi in tutto, è $x^* = (1, 5, 0, 0, 3, 10, 2, 0, 4, 0)$ con costo **109** (uguale alla PL).

---

## Esercizio 2

### a) Dijkstra

| | iter 1 | iter 2 | iter 3 | iter 4 | iter 5 | iter 6 |
|---|---|---|---|---|---|---|
| nodo visitato | 1 | 2 | 3 | 4 | 5 | 6 |
| nodo 2: $\pi$, $p$ | 8, 1 | 8, 1 | 8, 1 | 8, 1 | 8, 1 | 8, 1 |
| nodo 3: $\pi$, $p$ | 8, 1 | 8, 1 | 8, 1 | 8, 1 | 8, 1 | 8, 1 |
| nodo 4: $\pi$, $p$ | $+\infty$, −1 | 12, 2 | **10, 3** | 10, 3 | 10, 3 | 10, 3 |
| nodo 5: $\pi$, $p$ | $+\infty$, −1 | $+\infty$, −1 | 11, 3 | 11, 3 | 11, 3 | 11, 3 |
| nodo 6: $\pi$, $p$ | $+\infty$, −1 | 17, 2 | 17, 2 | **12, 4** | 12, 4 | 12, 4 |
| insieme $Q$ | 2, 3 | 3, 4, 6 | 4, 5, 6 | 5, 6 | 6 | $\emptyset$ |

- da 1: $\pi_2 = 8$, $\pi_3 = 8$.
- da 2 (parità 2-3 a 8, estraggo 2): $\pi_3 = 8 \le 12$; $\pi_4 = 8 + 4 = 12$; $\pi_6 = 8 + 9 = 17$.
- da 3: $\pi_4 = 8 + 2 = 10 < 12$ (**aggiornato**, $p_4 = 3$); $\pi_5 = 8 + 3 = 11$; $\pi_6 = 17 \le 18$.
- da 4: $\pi_6 = 10 + 2 = 12 < 17$ (**aggiornato**, $p_6 = 4$).
- da 5: $\pi_6 = 12 \le 19$. Da 6: nessun arco uscente.

Tranello: due etichette cambiano due volte, e il nodo 2, estratto per primo, alla fine è una foglia.

$$T = \{(1,2),\ (1,3),\ (3,4),\ (3,5),\ (4,6)\} \qquad \pi = (0,\ 8,\ 8,\ 10,\ 11,\ 12)$$

```mermaid
flowchart LR
    A1((1)) -- "8" --> A2((2))
    A1 -- "8" --> A3((3))
    A3 -- "2" --> A4((4))
    A3 -- "3" --> A5((5))
    A4 -- "2" --> A6((6))
```

**Flusso:** $b = (-5, 1, 1, 1, 1, 1)$. Foglie: $x_{12} = 1$, $x_{35} = 1$, $x_{46} = 1$; poi $x_{34} = 1 + 1 = 2$, $x_{13} = 1 + 2 + 1 = 4$:
$$\bar x = (1,\ 4,\ 0,\ 0,\ 0,\ 2,\ 1,\ 0,\ 1,\ 0), \qquad c^T\bar x = 8 + 32 + 4 + 3 + 2 = 49 = 8 + 8 + 10 + 11 + 12.$$

### b) Flusso massimo

$x = (4, 5, 0, 4, 0, 0, 5, 0, 4, 5 \mid 9)$: bilanci rispettati, capacità rispettate, $v = 9$.

| | archi |
|---|---|
| $0 < x < u$ | (1,2) 4/9, (1,3) 5/12, (2,4) 4/5, (6,1) 9/$M$ |
| $x = u$ | (3,5) 5/5, (4,6) 4/4, (5,6) 5/5 |
| $x = 0$ | (2,3), (2,6), (3,4), (3,6) |

**Tranello: solo 4 archi interni** (ne servono $n - 1 = 5$). Il flusso è di base ma **degenere**: per completare l'albero serve un arco che colleghi il nodo 5, cioè $(3,5)$ oppure $(5,6)$ (entrambi saturi). Ci sono **due basi** possibili, il passo si può fare con una qualsiasi:

| | Base A: $T \ni (3,5)$ | Base B: $T \ni (5,6)$ |
|---|---|---|
| $T$ | (1,2) (1,3) (2,4) (3,5) (6,1) | (1,2) (1,3) (2,4) (5,6) (6,1) |
| $U$ | (4,6) (5,6) | (3,5) (4,6) |
| $\pi$ | $(0, 0, 0, 0, 0, 1)$ | $(0, 0, 0, 0, 1, 1)$ |

In entrambe le basi $\pi_6 = \pi_1 - c_{61} = 1$, gli altri nodi sono collegati a 1 con archi di costo 0. Bellman ($c^\pi_{ij} = \pi_i - \pi_j$): in $L$ violano $(2,6)$ e $(3,6)$ con $-1$; il primo è $(2,6)$.

- Entra $k = (2,6)$, ciclo concorde $2 \to 6 \to 1 \to 2$: $C^+ = \{(2,6), (6,1), (1,2)\}$, $C^- = \emptyset$.
- $\vartheta^+ = \min\{11 - 0,\ M - 9,\ 9 - 4\} = 5$: esce $(1,2)$, che si satura.
- $x = (9, 5, 0, 4, 5, 0, 5, 0, 4, 5 \mid 14)$, **$v = 14$** (stesso risultato con le due basi).

**FFEK** dal flusso dato:

| cammino aumentante | $\delta$ | $x$ | $v$ |
|---|---|---|---|
| 1-2-6 | 5 | $(9, 5, 0, 4, 5, 0, 5, 0, 4, 5)$ | 14 |
| 1-3-6 | 5 | $(9, 10, 0, 4, 5, 0, 5, 5, 4, 5)$ | 19 |
| 1-3-4-2-6 | 2 | $(9, 12, 0, 2, 7, 2, 5, 5, 4, 5)$ | 21 |

- Terza ricerca: $(1,2)$, $(3,5)$, $(3,6)$, $(4,6)$ sono saturi. Da 1 si raggiunge 3 ($r_{13} = 2$); da 3 si raggiunge 4 ($r_{34} = 10$); da 4 non si va a 6 ($r_{46} = 0$) ma si può **tornare indietro su $(2,4)$** ($r_{42} = x_{24} = 4$) e da 2 si va a 6 ($r_{26} = 6$). $\delta = \min\{2, 10, 4, 6\} = 2$: il flusso su $(2,4)$ **scende** da 4 a 2.
- Quarta ricerca: $r_{12} = r_{13} = 0$, nessun arco entra in 1: STOP.

**Taglio minimo:** $N_s = \{1\}$, capacità $u_{12} + u_{13} = 9 + 12 = 21 = v$.

(Partendo da $x = 0$: 1-2-6 [9], 1-3-6 [5], 1-3-4-6 [4], 1-3-5-6 [3], stesso valore 21.)

### ★ c) Aumentare la capacità di (1,2)

Il taglio $\{1\}$ è l'unico di capacità 21 (il secondo migliore vale 23). Con $u_{12} = 9 + \delta$:
- tagli che contengono $(1,2)$: $\{1\}$ vale $21 + \delta$, $\{1,3,4\}$ e $\{1,3,4,5\}$ valgono $23 + \delta$;
- il miglior taglio che **non** contiene $(1,2)$ è $N_s = \{1,2,3,4\}$: archi $(2,6), (3,5), (3,6), (4,6)$, capacità $11 + 5 + 5 + 4 = 25$.

Il flusso massimo è $\min\{21 + \delta,\ 25\}$: cresce di 1 per ogni unità in più fino a $\delta = 4$, cioè **$u_{12} = 13$, flusso massimo 25**. Oltre non serve: il collo di bottiglia diventa il taglio $\{1,2,3,4\}$. (Verificato ricalcolando il max flow per $\delta = 0, \dots, 6$: 21, 22, 23, 24, 25, 25, 25.)

---

## Esercizio 3

$f = 2x_1 + x_2$, $g_1 = 20 - x_1^2 - x_2^2$ (**fuori** dal cerchio di raggio $\sqrt{20}$), $g_2 = x_2 - 2x_1$ (sotto la retta $x_2 = 2x_1$).
$$\nabla f = (2, 1), \quad \nabla g_1 = (-2x_1, -2x_2), \quad \nabla g_2 = (-2, 1), \quad H_f = 0,\ H_{g_1} = -2I.$$

**Regolare?** Slater **non si applica** ($g_1$ è concava, non convessa). Si controllano i gradienti dei vincoli attivi: $\nabla g_1 \ne 0$ su tutto il cerchio, $\nabla g_2 \ne 0$; dove sono attivi entrambi, $(2,4)$ e $(-2,-4)$, $\det\begin{pmatrix} -4 & -8 \\ -2 & 1 \end{pmatrix} = -20 \ne 0$ e $\det\begin{pmatrix} 4 & 8 \\ -2 & 1 \end{pmatrix} = 20 \ne 0$: linearmente indipendenti. Quindi **sì, regolare** in ogni punto.

**Convesso o concavo?** $f$ è lineare (convessa e concava), ma $D$ **non è convesso** (è l'esterno di un cerchio): il problema non è né convesso né concavo. $D$ non è limitato e $f$ non è limitata né sopra né sotto su $D$: per $t \to +\infty$, $(t, 0) \in D$ dà $f \to +\infty$ e $(-t, -2t) \in D$ dà $f = -4t \to -\infty$. **Non esistono massimo né minimo globale.**

**LKKT:** $\begin{cases} 2 - 2\lambda_1x_1 - 2\lambda_2 = 0 \\ 1 - 2\lambda_1x_2 + \lambda_2 = 0 \end{cases}$

| $x$ | attivi | $\lambda$ | $f$ | Max glob | Max loc | Min glob | Min loc | Sella |
|---|---|---|---|---|---|---|---|---|
| $(4, 2)$ | $g_1$ | $\left(\frac14,\ 0\right)$ | 10 | NO | NO | NO | NO | **SI** |
| $(2, 4)$ | $g_1, g_2$ | $\left(\frac15,\ \frac35\right)$ | 8 | NO | NO | NO | **SI** | NO |
| $(-2, -4)$ | $g_1, g_2$ | $\left(-\frac15,\ \frac35\right)$ | $-8$ | NO | NO | NO | NO | **SI** |

- $(4,2)$: $g_2 = 2 - 8 < 0 \Rightarrow \lambda_2 = 0$, $2 - 8\lambda_1 = 0 \Rightarrow \lambda_1 = \frac14 \ge 0$: candidato **minimo**. Secondo ordine: $H_{xx}L = \frac14(-2I) = -\frac12I$; cono critico $\nabla g_1 \cdot d = -8d_1 - 4d_2 = 0$, cioè $d = t(1, -2)$: $d^TH_{xx}L\,d = -\frac52t^2 < 0$. La condizione necessaria per il minimo fallisce, e $\lambda_1 > 0$ esclude il massimo: **sella** (tranello: $\lambda \ge 0$ non basta!).
- $(2,4)$: dal sistema $2 - 4\lambda_1 - 2\lambda_2 = 0$, $1 - 8\lambda_1 + \lambda_2 = 0$: $\lambda = \left(\frac15, \frac35\right) > 0$. Due vincoli attivi indipendenti con $\lambda > 0$: cono critico $= \{0\}$, la condizione sufficiente vale: **minimo locale stretto**. Non globale (non esiste il minimo globale).
- $(-2,-4)$: $2 + 4\lambda_1 - 2\lambda_2 = 0$, $1 + 8\lambda_1 + \lambda_2 = 0 \Rightarrow \lambda = \left(-\frac15, \frac35\right)$: **discordi, sella**.

**Direzioni in $(4,2)$.** $\nabla f = (2, 1)$, attivo solo $g_1$ con $\nabla g_1(4,2) = (-8, -4)$.
- **Ascesa:** $d = (1, 0)$: $\nabla f \cdot d = 2 > 0$ ed è ammissibile ($\nabla g_1 \cdot d = -8 < 0$: ci si allontana dal cerchio). Infatti $f(4 + t, 2) = 10 + 2t$.
- **Discesa: non esiste** (in linea retta). Serve $2d_1 + d_2 < 0$, ma allora $\nabla g_1 \cdot d = -4(2d_1 + d_2) > 0$ e si entra nel cerchio: $g_1(x + td) = -4t(2d_1 + d_2) - t^2\|d\|^2 > 0$ per $t$ piccolo. Lungo la tangente $d = (1, -2)$ si resta in $D$ ma $f$ resta **costante** ($\nabla f \cdot d = 0$, $f$ lineare).
- $f$ scende solo muovendosi **lungo la circonferenza**: $(4,2)$ è il punto della circonferenza in cui $2x_1 + x_2$ è massima ($2x_1 + x_2 \le \sqrt5 \cdot \sqrt{20} = 10$), quindi spostandosi sul bordo $f < 10$. È per questo che è una sella pur non avendo direzioni rettilinee di discesa (stesso tranello del punto $(-2,0)$ nella simulazione del 2-12).

---

## Esercizio 4

$f = x_1^2 - 2x_1x_2 + 2x_2^2 - 6x_1$, $\nabla f = (2x_1 - 2x_2 - 6,\ -2x_1 + 4x_2)$, $H_f = \begin{pmatrix} 2 & -2 \\ -2 & 4 \end{pmatrix}$: $\det = 4 > 0$, traccia $> 0$, **definita positiva**: $f$ convessa, il problema è convesso.

Vertici di $P$: $(0,0)$ [1,2], $(4,0)$ [2,3], $(4,2)$ [3,4], $(1,3)$ [1,4].

$x^0 = (4,0)$: è un **vertice**, attivi i vincoli 2 e 3. $f(x^0) = -8$, $\nabla f(x^0) = (2, -8)$.

### Gradiente proiettato

| Punto | Matrice $M$ | Matrice $H$ | Direzione | Max spostamento | Passo | Nuovo punto |
|---|---|---|---|---|---|---|
| $(4, 0)$ | $\begin{pmatrix} 0 & -1 \\ 1 & 0 \end{pmatrix}$ | $0$ | $(0, 0)$ | | | |
| $(4, 0)$ | $(1,\ 0)$ | $\begin{pmatrix} 0 & 0 \\ 0 & 1 \end{pmatrix}$ | $(0,\ 8)$ | $\frac14$ | $\frac14$ | $(4,\ 2)$ |

- Con entrambi i vincoli attivi $M$ è invertibile, $H = 0$ e $d = 0$: si calcolano i moltiplicatori $u = -(MM^T)^{-1}M\nabla f = -M\nabla f = -(8,\ 2) = (-8,\ -2)$ (ordine: vincolo 2, vincolo 3).
- **Tranello: sono negativi tutti e due.** Si toglie la riga con il moltiplicatore **più negativo** ($u_j = \min u_i$): il vincolo 2 ($-x_2 \le 0$, $u = -8$). Resta $M = (1, 0)$ (vincolo $x_1 \le 4$).
- $H = I - M^T(MM^T)^{-1}M = \mathrm{diag}(0, 1)$, $d = -H\nabla f = (0, 8)$: si sale lungo il lato $x_1 = 4$.
- $\hat t$: $A_1d = 8$, rapporto $\frac{0 + 12}{8} = \frac32$; $A_4d = 24$, rapporto $\frac{10 - 4}{24} = \frac14$; quindi $\hat t = \frac14$.
- $\varphi(t) = f(4, 8t) = 128t^2 - 64t - 8$, minimo in $t = \frac14 = \hat t$. $x^1 = (4, 2)$, $f(x^1) = -16$.

(Se si togliesse invece il vincolo 3, $d = (-2, 0)$: anche quella è una direzione di discesa, ma la regola del corso dice di togliere il moltiplicatore minimo.)

### Frank-Wolfe

| Punto | Funzione obiettivo linearizzato | Sol. ottima linearizzato | Direzione | Passo | Nuovo punto |
|---|---|---|---|---|---|
| $(4, 0)$ | $2x_1 - 8x_2$ | $(1,\ 3)$ | $(-3,\ 3)$ | $\frac13$ | $(3,\ 1)$ |

- Vertici: $(0,0) \to 0$, $(4,0) \to 8$, $(4,2) \to -8$, $(1,3) \to -22$: $y^0 = (1, 3)$.
- $\varphi(t) = f(4 - 3t, 3t) = 45t^2 - 30t - 8$, minimo in $t = \frac13 \in [0,1]$. $x^1 = (3, 1)$, $f(x^1) = -13$.

**Confronto:** il gradiente proiettato arriva in $(4,2)$ con $f = -16$, Frank-Wolfe in $(3,1)$ con $f = -13$. Qui conviene il gradiente proiettato (al contrario della Simulazione 1).

### $(3,1)$ è ottimo?

**No.** $(3,1)$ è interno a $P$ ($-8 < 0$, $-1 < 0$, $3 < 4$, $6 < 10$) e $\nabla f(3,1) = (-2, -2) \ne 0$: non è nemmeno un punto stazionario.

L'ottimo è il punto trovato dal gradiente proiettato, $(4,2)$: attivi i vincoli 3 e 4, $\nabla f(4,2) = (-2, 0)$, e da $\nabla f + \lambda_3(1, 0) + \lambda_4(1, 3) = 0$ si ha $\lambda_4 = 0$, $\lambda_3 = 2 \ge 0$. Problema convesso $\Rightarrow$ **$(4,2)$ è il minimo globale**, $f^* = -16$.
