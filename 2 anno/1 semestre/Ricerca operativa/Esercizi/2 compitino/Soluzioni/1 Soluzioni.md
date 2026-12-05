# Soluzioni Simulazione 1 (2° compitino)

Convenzioni del corso (Pappalardo), le stesse della simulazione del 2-12:

- Reti: $\min\ c^Tx,\ Ex = b,\ 0 \le x \le u$ (entrante − uscente $= b_i$, $b_i < 0$ nodo sorgente); flusso di base con la visita posticipata per foglie, potenziali nodali con la visita anticipata dalla radice ($\pi_1 = 0$); $c^\pi_{ij} = c_{ij} + \pi_i - \pi_j$, Bellman: $c^\pi \ge 0$ su $L$, $c^\pi \le 0$ su $U$. Arco entrante = primo violatore in ordine lessicografico; a parità esce il primo in ordine lessicografico.
- PNL: $L = f + \sum \lambda_i g_i + \sum \mu_j h_j$ con $g_i \le 0$. Minimo $\Rightarrow \lambda \ge 0$, massimo $\Rightarrow \lambda \le 0$, moltiplicatori discordi $\Rightarrow$ sella.

Flussi nell'ordine $(x_{12}, x_{13}, x_{23}, x_{24}, x_{26}, x_{34}, x_{35}, x_{36}, x_{46}, x_{56})$, potenziali $(\pi_1, \dots, \pi_6)$. Tutti i numeri sono stati controllati al computer (simplesso fino all'ottimo confrontato con la PL, max flow confrontato con networkx, LKKT risolto simbolicamente e classificazione verificata campionando $f$ vicino a ogni punto).

---

## Esercizio 1

### Flusso e potenziale di base

$T = \{(1,2), (1,3), (2,4), (2,6), (3,5)\}$, $U = \{(5,6)\}$, $L = \{(2,3), (3,4), (3,6), (4,6)\}$.

**Flusso (visita posticipata per foglie).** Archi di $L$ a 0, $x_{56} = u_{56} = 3$.

| Nodo (foglia) | Bilancio (entrante − uscente $= b_i$) | Arco di $T$ |
|---|---|---|
| 4 | $x_{24} = 5$ | $x_{24} = 5$ |
| 5 | $x_{35} - 3 = 5$ | $x_{35} = 8$ |
| 3 | $x_{13} - 8 = -5$ | $x_{13} = 3$ |
| 1 | $-x_{12} - 3 = -7$ | $x_{12} = 4$ |
| 2 | $4 - 5 - x_{26} = -5$ | $x_{26} = 4$ |

(controllo sul nodo 6: $x_{26} + x_{56} = 4 + 3 = 7$ ✓)

**Potenziali (visita anticipata da 1).** Tutti gli archi di $T$ si percorrono nel loro verso:

| Arco di $T$ | verso | Potenziale |
|---|---|---|
| (1,2) | concorde | $\pi_2 = 0 + 2 = 2$ |
| (1,3) | concorde | $\pi_3 = 0 + 9 = 9$ |
| (2,4) | concorde | $\pi_4 = 2 + 7 = 9$ |
| (2,6) | concorde | $\pi_6 = 2 + 5 = 7$ |
| (3,5) | concorde | $\pi_5 = 9 + 5 = 14$ |

| Arco | Insieme | $c^\pi_{ij}$ | Bellman |
|---|---|---|---|
| (2,3) | $L$ | $5 + 2 - 9 = -2$ | **violata** |
| (3,4) | $L$ | $7 + 9 - 9 = 7$ | ok |
| (3,6) | $L$ | $2 + 9 - 7 = 4$ | ok |
| (4,6) | $L$ | $5 + 9 - 7 = 7$ | ok |
| (5,6) | $U$ | $7 + 14 - 7 = 14$ | **violata** ($> 0$ su $U$) |

| Vettore | Archi di $T$ | Archi di $U$ | Ammissibile | Degenere | Ottimo |
|---|---|---|---|---|---|
| $x = (4, 3, 0, 5, 4, 0, 8, 0, 0, 3)$ | (1,2) (1,3) (2,4) (2,6) (3,5) | (5,6) | SI | NO | NO |
| $\pi = (0, 2, 9, 9, 14, 7)$ | (1,2) (1,3) (2,4) (2,6) (3,5) | (5,6) | NO | NO | NO |

- $x$ è ammissibile ($0 < x_T < u_T$: $4 < 6$, $3 < 5$, $5 < 10$, $4 < 9$, $8 < 11$) e **non degenere**.
- $\pi$ non è degenere (nessun $c^\pi = 0$ fuori base) e non è ammissibile.
- Il flusso è non degenere, quindi l'unico potenziale complementare è $\pi$, che viola Bellman: **il flusso non è ottimo**. Costo $c^Tx = 8 + 27 + 35 + 20 + 40 + 21 = 151$.

### Due passi del simplesso

| | passo 1 | passo 2 |
|---|---|---|
| Archi di $T$ | (1,2) (1,3) (2,4) (2,6) (3,5) | (1,3) (2,3) (2,4) (2,6) (3,5) |
| Archi di $U$ | (5,6) | (1,2) (5,6) |
| $x$ | $(4, 3, 0, 5, 4, 0, 8, 0, 0, 3)$ | $(6, 1, 2, 5, 4, 0, 8, 0, 0, 3)$ |
| costo di $x$ | 151 | 147 |
| $\pi$ | $(0, 2, 9, 9, 14, 7)$ | $(0, 4, 9, 11, 14, 9)$ |
| flusso degenere? | NO | NO |
| potenziale degenere? | NO | NO |
| $k$ (arco entrante) | (2,3) | (5,6) |
| $\vartheta^+$ (archi concordi) | 2 | 5 |
| $\vartheta^-$ (archi discordi) | 3 | 2 |
| $h$ (arco uscente) | (1,2) | (2,3) |

**Passo 1, caso 1 ($k \in L$), si satura un arco.**
- Violatori: $(2,3) \in L$ e $(5,6) \in U$; entra il primo in ordine lessicografico, $k = (2,3)$, $c^\pi_{23} = -2$.
- Ciclo concorde a $(2,3)$: $2 \to 3 \to 1 \to 2$. $C^+ = \{(2,3), (1,2)\}$, $C^- = \{(1,3)\}$.
- $\vartheta^+ = \min\{11 - 0,\ 6 - 4\} = 2$; $\vartheta^- = x_{13} = 3$; $\vartheta = 2$.
- Esce $h = (1,2)$, che si **satura** e va in $U$.
- Convenienza: $c^Tx(\vartheta) = 151 + 2 \cdot (-2) = 147$.

**Nuova base:** $T = \{(1,3), (2,3), (2,4), (2,6), (3,5)\}$, $U = \{(1,2), (5,6)\}$, $x = (6, 1, 2, 5, 4, 0, 8, 0, 0, 3)$, non degenere.

Potenziali: ora il nodo 2 è appeso al nodo 3 tramite $(2,3)$, percorso al contrario.

| Arco di $T$ | verso | Potenziale |
|---|---|---|
| (1,3) | concorde | $\pi_3 = 0 + 9 = 9$ |
| (2,3) | discorde | $\pi_2 = 9 - 5 = 4$ |
| (3,5) | concorde | $\pi_5 = 9 + 5 = 14$ |
| (2,4) | concorde | $\pi_4 = 4 + 7 = 11$ |
| (2,6) | concorde | $\pi_6 = 4 + 5 = 9$ |

| Arco | Insieme | $c^\pi_{ij}$ | Bellman |
|---|---|---|---|
| (1,2) | $U$ | $2 + 0 - 4 = -2$ | ok |
| (3,4) | $L$ | $7 + 9 - 11 = 5$ | ok |
| (3,6) | $L$ | $2 + 9 - 9 = 2$ | ok |
| (4,6) | $L$ | $5 + 11 - 9 = 7$ | ok |
| (5,6) | $U$ | $7 + 14 - 9 = 12$ | **violata** |

**Passo 2, caso 2 ($k \in U$), si svuota un arco.**
- Entra $k = (5,6) \in U$, $c^\pi_{56} = 12 > 0$.
- Ciclo discorde a $(5,6)$ (si percorre da 6 verso 5): $6 \to 5 \to 3 \to 2 \to 6$. $C^+ = \{(2,6)\}$, $C^- = \{(5,6), (3,5), (2,3)\}$.
- $\vartheta^+ = u_{26} - x_{26} = 9 - 4 = 5$; $\vartheta^- = \min\{3, 8, 2\} = 2$; $\vartheta = 2$.
- Esce $h = (2,3)$, che si **svuota** e va in $L$; $(5,6)$ passa da $U$ a $T$.
- Convenienza: $c^Tx(\vartheta) = 147 - 2 \cdot 12 = 123$.

**Dopo due passi:** $T = \{(1,3), (2,4), (2,6), (3,5), (5,6)\}$, $U = \{(1,2)\}$,
$$x = (6,\ 1,\ 0,\ 5,\ 6,\ 0,\ 6,\ 0,\ 0,\ 1) \qquad \text{costo } 123 \qquad \pi = (0,\ 16,\ 9,\ 23,\ 14,\ 21)$$
Non ancora ottimo: $c^\pi_{34} = -7$ e $c^\pi_{36} = -10$ su archi di $L$.

> [!tip] Controllo
> Proseguendo, dopo altri 2 passi si arriva all'ottimo $x^* = (6, 1, 0, 5, 6, 0, 5, 1, 0, 0)$, costo **113**, $\pi^* = (0, 6, 9, 13, 14, 11)$, $T^* = \{(1,3),(2,4),(2,6),(3,5),(3,6)\}$, $U^* = \{(1,2)\}$ (stesso valore della PL risolta al computer).

### ★ Rete con due flussi ottimi non degeneri

**Idea.** Due flussi di base ottimi diversi si ottengono quando all'ottimo il **potenziale è degenere** (un arco fuori base ha $c^\pi = 0$): facendolo entrare il costo non cambia ($c^Tx(\vartheta) = c^Tx + \vartheta \cdot 0$), ma se $\vartheta > 0$ il flusso cambia. Basta poi scegliere le capacità in modo che nessun arco dei due alberi sia vuoto o saturo.

**Esempio** (verificato enumerando tutte le basi): nodi 1, 2, 3, 4, $b = (-4, 0, 0, 4)$.

| Arco | (1,2) | (1,3) | (2,3) | (2,4) | (3,4) |
|---|---|---|---|---|---|
| Costo | 4 | 5 | 1 | 2 | 2 |
| Capacità | 6 | 6 | 3 | 2 | 6 |

- Base 1: $T = \{(1,2), (1,3), (3,4)\}$, $U = \{(2,4)\}$: $x = (2, 2, 0, 2, 2)$, costo $8 + 10 + 4 + 4 = 26$.
- Base 2: $T = \{(1,2), (2,3), (3,4)\}$, $U = \{(2,4)\}$: $x = (4, 0, 2, 2, 2)$, costo $16 + 2 + 4 + 4 = 26$.
- In entrambe $\pi = (0, 4, 5, 7)$ e Bellman vale: $c^\pi_{24} = 2 + 4 - 7 = -1 \le 0$ su $U$, e l'arco in $L$ ha $c^\pi = 0$ ($c^\pi_{23} = 1 + 4 - 5 = 0$ nella base 1, $c^\pi_{13} = 5 + 0 - 5 = 0$ nella base 2). Quindi entrambe sono ottime.
- Entrambi i flussi sono **non degeneri**: gli archi di $T$ hanno $0 < x < u$ ($2, 2, 2$ nella base 1 e $4, 2, 2$ nella base 2).

(Interpretazione: i cammini $1 \to 3 \to 4$ e $1 \to 2 \to 3 \to 4$ costano entrambi 7, il cammino $1 \to 2 \to 4$ costa 6 ma ha capacità 2, quindi le altre 2 unità si possono dividere come si vuole tra i due cammini da 7.)

---

## Esercizio 2

### a) Dijkstra

Partenza: $\pi = (0, +\infty, \dots)$, $p = (0, -1, \dots, -1)$, $Q = \{1\}$. A ogni iterazione si estrae il nodo di $Q$ con $\pi$ minimo (a parità, indice minore).

| | iter 1 | iter 2 | iter 3 | iter 4 | iter 5 | iter 6 |
|---|---|---|---|---|---|---|
| nodo visitato | 1 | 2 | 3 | 6 | 4 | 5 |
| nodo 2: $\pi$, $p$ | 2, 1 | 2, 1 | 2, 1 | 2, 1 | 2, 1 | 2, 1 |
| nodo 3: $\pi$, $p$ | 9, 1 | **7, 2** | 7, 2 | 7, 2 | 7, 2 | 7, 2 |
| nodo 4: $\pi$, $p$ | $+\infty$, −1 | 9, 2 | 9, 2 | 9, 2 | 9, 2 | 9, 2 |
| nodo 5: $\pi$, $p$ | $+\infty$, −1 | $+\infty$, −1 | 12, 3 | 12, 3 | 12, 3 | 12, 3 |
| nodo 6: $\pi$, $p$ | $+\infty$, −1 | 7, 2 | 7, 2 | 7, 2 | 7, 2 | 7, 2 |
| insieme $Q$ | 2, 3 | 3, 4, 6 | 4, 5, 6 | 4, 5 | 5 | $\emptyset$ |

- da 1: $\pi_2 = 0 + 2 = 2$, $\pi_3 = 0 + 9 = 9$.
- da 2: $\pi_3 = 2 + 5 = 7 < 9$ (**aggiornato**, il predecessore di 3 diventa 2), $\pi_4 = 2 + 7 = 9$, $\pi_6 = 2 + 5 = 7$.
- da 3 (parità tra 3 e 6 con $\pi = 7$, estraggo 3): $\pi_4 = 9 \le 7 + 7$, $\pi_5 = 7 + 5 = 12$, $\pi_6 = 7 \le 7 + 2$.
- da 6: nessun arco uscente. Da 4: $\pi_6 = 7 \le 9 + 5$. Da 5: $\pi_6 = 7 \le 12 + 7$.

$p = (0, 1, 2, 2, 3, 2)$:
$$T = \{(1,2),\ (2,3),\ (2,4),\ (2,6),\ (3,5)\} \qquad \pi = (0,\ 2,\ 7,\ 9,\ 12,\ 7)$$

```mermaid
flowchart LR
    A1((1)) -- "2" --> A2((2))
    A2 -- "5" --> A3((3))
    A2 -- "7" --> A4((4))
    A2 -- "5" --> A6((6))
    A3 -- "5" --> A5((5))
```

**In termini di flusso:** $b = (-5, 1, 1, 1, 1, 1)$, $x \ge 0$. Visita per foglie: $x_{24} = x_{26} = x_{35} = 1$, poi $x_{23} = 1 + 1 = 2$ (il nodo 3 tiene 1 unità e ne passa 1 a 5), $x_{12} = 1 + 2 + 1 + 1 = 5$:
$$\bar x = (5,\ 0,\ 2,\ 1,\ 1,\ 0,\ 1,\ 0,\ 0,\ 0), \qquad c^T\bar x = 10 + 10 + 7 + 5 + 5 = 37 = 2 + 7 + 9 + 12 + 7.$$

### b) Flusso massimo da 1 a 6

Arco fittizio $(6,1)$ con costo $-1$ e capacità $M$, tutti gli altri costi 0, bilanci 0. L'undicesima componente è $x_{61}$.

$x = (4, 3, 0, 4, 0, 0, 3, 0, 4, 3 \mid 7)$ rispetta i bilanci (nodo 2: $4 = 4$, nodo 3: $3 = 3$, nodo 4: $4 = 4$, nodo 5: $3 = 3$) e le capacità, $v = 7$.

| | archi |
|---|---|
| $0 < x < u$ | (1,2) 4/6, (1,3) 3/5, (2,4) 4/10, (3,5) 3/11, (6,1) 7/$M$ |
| $x = u$ | (4,6) 4/4, (5,6) 3/3 |
| $x = 0$ | (2,3), (2,6), (3,4), (3,6) |

Gli archi interni sono esattamente 5 e formano un albero di copertura: $x$ è un **flusso di base non degenere** con base unica, il passo **si può fare**.

$T = \{(1,2), (1,3), (2,4), (3,5), (6,1)\}$, $U = \{(4,6), (5,6)\}$. Potenziali: $\pi_2 = \pi_3 = \pi_4 = \pi_5 = 0$, $\pi_6 = \pi_1 - c_{61} = 0 - (-1) = 1$:
$$\pi = (0, 0, 0, 0, 0, 1)$$
(il taglio "proposto" $N_s = \{1,2,3,4,5\}$ ha capacità $9 + 3 + 4 + 3 = 19 > 7$).

| Arco | Insieme | $c^\pi_{ij} = \pi_i - \pi_j$ | Bellman |
|---|---|---|---|
| (2,3) | $L$ | 0 | ok (potenziale degenere) |
| (2,6) | $L$ | $-1$ | **violata** (prima) |
| (3,4) | $L$ | 0 | ok |
| (3,6) | $L$ | $-1$ | violata |
| (4,6) | $U$ | $-1$ | ok |
| (5,6) | $U$ | $-1$ | ok |

- Entra $k = (2,6)$, ciclo concorde $2 \to 6 \to 1 \to 2$, $C^+ = \{(2,6), (6,1), (1,2)\}$, $C^- = \emptyset$.
- $\vartheta^+ = \min\{9 - 0,\ M - 7,\ 6 - 4\} = 2$, $\vartheta^- = +\infty$: esce $(1,2)$, che si satura.
- $x = (6, 3, 0, 4, 2, 0, 3, 0, 4, 3 \mid 9)$, **$v = 9$**.

**FFEK** (partendo dal flusso dato, ricerca in ampiezza da 1 sul grafo residuo):

| cammino aumentante | $\delta$ | $x$ | $v$ |
|---|---|---|---|
| 1-2-6 | 2 | $(6, 3, 0, 4, 2, 0, 3, 0, 4, 3)$ | 9 |
| 1-3-6 | 2 | $(6, 5, 0, 4, 2, 0, 3, 2, 4, 3)$ | 11 |

Poi $r_{12} = r_{13} = 0$ e in 1 non entra nessun arco: STOP. **Taglio minimo** $N_s = \{1\}$, $N_t = \{2,3,4,5,6\}$, capacità $u_{12} + u_{13} = 6 + 5 = 11 = v$.

(Partendo dal flusso nullo: 1-2-6 con $\delta = 6$, 1-3-6 con $\delta = 3$, 1-3-4-6 con $\delta = 2$, stesso valore 11 e stesso taglio.)

---

## Esercizio 3

$f = -4x_1 + x_2^2$, $g_1 = x_1^2 + x_2^2 - 5$ (cerchio di raggio $\sqrt5$), $g_2 = 4x_1 + x_2^2 - 8$ (a sinistra della parabola $x_1 = 2 - x_2^2/4$).
$$\nabla f = (-4,\ 2x_2), \quad \nabla g_1 = (2x_1,\ 2x_2), \quad \nabla g_2 = (4,\ 2x_2), \quad H_f = \mathrm{diag}(0, 2),\ H_{g_1} = \mathrm{diag}(2,2),\ H_{g_2} = \mathrm{diag}(0,2).$$

**Regolare?** Sì: $g_1, g_2$ convesse e $g(0,0) = (-5, -8) < 0$ (Slater). $D$ è anche convesso e compatto, quindi esistono massimo e minimo globale.

**Convesso o concavo?** $f$ convessa ($H_f \succeq 0$): il problema di **minimo è convesso**, quello di massimo non è concavo.

**LKKT:** $\begin{cases} -4 + 2\lambda_1x_1 + 4\lambda_2 = 0 \\ 2x_2(1 + \lambda_1 + \lambda_2) = 0 \end{cases}$

| $x$ | attivi | $\lambda$ | $f$ | Max glob | Max loc | Min glob | Min loc | Sella |
|---|---|---|---|---|---|---|---|---|
| $(2, 0)$ | $g_2$ | $(0,\ 1)$ | $-8$ | NO | NO | **SI** | **SI** | NO |
| $(-\sqrt5, 0)$ | $g_1$ | $\left(-\tfrac{2}{\sqrt5},\ 0\right)$ | $4\sqrt5 \approx 8.94$ | NO | NO | NO | NO | **SI** |
| $(-2, \pm1)$ | $g_1$ | $(-1,\ 0)$ | $9$ | **SI** | **SI** | NO | NO | NO |
| $(1, \pm2)$ | $g_1, g_2$ | $(-4,\ 3)$ | $0$ | NO | NO | NO | NO | **SI** |

- $(2,0)$: $\lambda_1 = 0$, $-4 + 4\lambda_2 = 0 \Rightarrow \lambda_2 = 1 \ge 0$; problema di minimo convesso $\Rightarrow$ **minimo globale**.
- $(-\sqrt5, 0)$: $\lambda_2 = 0$, $-4 - 2\sqrt5\lambda_1 = 0 \Rightarrow \lambda_1 = -\frac{2}{\sqrt5} < 0$: candidato massimo. $H_{xx}L = H_f + \lambda_1H_{g_1} = \mathrm{diag}\left(-\frac4{\sqrt5},\ 2 - \frac4{\sqrt5}\right)$. Cono critico: $\nabla g_1 \cdot d = -2\sqrt5\, d_1 = 0$, cioè $d = (0, d_2)$: $d^TH_{xx}L\,d = \left(2 - \frac4{\sqrt5}\right)d_2^2 \approx 0.21\, d_2^2 > 0$. La condizione necessaria per il massimo fallisce: **sella**. (Tranello: il valore $4\sqrt5 \approx 8.94$ è vicinissimo al massimo 9, ma lungo la circonferenza $f$ sale verso $(-2, \pm1)$.)
- $(-2, \pm1)$: $x_2 \ne 0 \Rightarrow 1 + \lambda_1 + \lambda_2 = 0$; $g_2 = -8 + 1 - 8 < 0 \Rightarrow \lambda_2 = 0$, $\lambda_1 = -1$; prima equazione: $-4 + 2(-1)(-2) = 0$ ✓. $H_{xx}L = \mathrm{diag}(0,2) - \mathrm{diag}(2,2) = \mathrm{diag}(-2, 0)$; cono critico $-4d_1 \pm 2d_2 = 0$, cioè $d = (1, \pm2)t$: $d^TH_{xx}L\,d = -2t^2 < 0$ $\Rightarrow$ massimo locale stretto. Valore 9, il più alto tra tutti: **massimo globale**.
- $(1, \pm2)$: entrambi attivi ($1 + 4 - 5 = 0$, $4 + 4 - 8 = 0$). Dalla seconda: $\lambda_1 + \lambda_2 = -1$; dalla prima: $2\lambda_1 + 4\lambda_2 = 4$. Quindi $\lambda_2 = 3$, $\lambda_1 = -4$: **discordi, sella**.

**Direzioni in $(1, 2)$.** $\nabla f(1,2) = (-4, 4)$; attivi $\nabla g_1 = (2, 4)$ e $\nabla g_2 = (4, 4)$.
- Ascesa: $d = (-1, 0)$. Ammissibile ($\nabla g_1 \cdot d = -2 < 0$, $\nabla g_2 \cdot d = -4 < 0$) e $\nabla f \cdot d = 4 > 0$. Infatti $f(1 - t, 2) = -4 + 4t$.
- Discesa: $d = (0, -1)$. Ammissibile ($-4 < 0$, $-4 < 0$) e $\nabla f \cdot d = -4 < 0$. Infatti $f(1, 2 - t) = -4t + t^2$.

Esistono entrambe, coerente con la sella.

---

## Esercizio 4

$f = x_1^2 - 2x_1x_2 - 2x_2$, $\nabla f = (2x_1 - 2x_2,\ -2x_1 - 2)$, $H_f = \begin{pmatrix} 2 & -2 \\ -2 & 0 \end{pmatrix}$, $\det H_f = -4 < 0$: **indefinita**, $f$ né convessa né concava.

Vertici di $P$: $(1,0)$ [vincoli 1,4], $(4,1)$ [1,2], $(3,4)$ [2,3], $(0,2)$ [3,4].

$x^0 = (5/2, 1/2)$: vincolo 1 attivo ($5/2 - 3/2 = 1$), gli altri no. $f(x^0) = \frac{11}4$, $\nabla f(x^0) = (4, -7)$.

### Gradiente proiettato

| Punto | Matrice $M$ | Matrice $H$ | Direzione | Max spostamento | Passo | Nuovo punto |
|---|---|---|---|---|---|---|
| $\left(\frac52, \frac12\right)$ | $(1,\ -3)$ | $\begin{pmatrix} \frac9{10} & \frac3{10} \\ \frac3{10} & \frac1{10}\end{pmatrix}$ | $\left(-\frac32,\ -\frac12\right)$ | 1 | 1 | $(1,\ 0)$ |

- $H = I - \frac1{10}\begin{pmatrix} 1 & -3 \\ -3 & 9 \end{pmatrix}$, $d = -H\nabla f = -\left(\frac{36 - 21}{10},\ \frac{12 - 7}{10}\right) = \left(-\frac32, -\frac12\right)$.
- $\hat t$: $A_2d = -5 < 0$; $A_3d = \frac32$, rapporto $\frac{6 + 7/2}{3/2} = \frac{19}3$; $A_4d = \frac72$, rapporto $\frac{-2 + 11/2}{7/2} = 1$. Quindi $\hat t = 1$ (si arriva sul vincolo 4, nel vertice $(1,0)$).
- $\varphi(t) = \frac34t^2 - \frac52t + \frac{11}4$, $\varphi'(t) = 0$ per $t = \frac53 > \hat t$: $\varphi$ è decrescente su $[0, 1]$, quindi **$t = \hat t = 1$** (tranello: il minimo di $\varphi$ cade fuori dall'intervallo).
- $x^1 = (1, 0)$, $f(x^1) = 1$.

### Frank-Wolfe

| Punto | Funzione obiettivo linearizzato | Sol. ottima linearizzato | Direzione | Passo | Nuovo punto |
|---|---|---|---|---|---|
| $\left(\frac52, \frac12\right)$ | $4x_1 - 7x_2$ | $(3,\ 4)$ | $\left(\frac12,\ \frac72\right)$ | 1 | $(3,\ 4)$ |

- Valori sui vertici: $(1,0) \to 4$, $(4,1) \to 9$, $(3,4) \to -16$, $(0,2) \to -14$. Minimo in $y^0 = (3,4)$.
- $\varphi(t) = -\frac{13}4t^2 - \frac{45}2t + \frac{11}4$ concava e decrescente su $[0,1]$: $t = 1$, $x^1 = (3,4)$, $f = -23$.

**Confronto:** il gradiente proiettato si ferma nel vertice $(1,0)$ con $f = 1$; Frank-Wolfe arriva in $(3,4)$ con $f = -23$, molto meglio.

### $(3,4)$ è ottimo?

Attivi: vincolo 2 ($9 + 4 = 13$) e vincolo 3 ($-6 + 12 = 6$). $\nabla f(3,4) = (-2, -8)$. LKKT: $\nabla f + \lambda_2(3, 1) + \lambda_3(-2, 3) = 0$:
$$\begin{cases} -2 + 3\lambda_2 - 2\lambda_3 = 0 \\ -8 + \lambda_2 + 3\lambda_3 = 0 \end{cases} \Rightarrow \lambda_2 = 2,\ \lambda_3 = 2 \ge 0.$$
(Equivalente col gradiente proiettato: $M$ con le righe 2 e 3 dà $H = 0$, $d = 0$ e $u = -(MM^T)^{-1}M\nabla f = (2, 2) \ge 0$: STOP.)

- $(3,4)$ è un punto LKKT con $\lambda > 0$ su due vincoli indipendenti: il cono critico è $\{0\}$ e la condizione sufficiente del secondo ordine vale banalmente, quindi è un **minimo locale stretto**.
- È anche **globale**: $P$ è compatto e i vincoli sono lineari (regolari), quindi il minimo globale esiste ed è una soluzione LKKT con $\lambda \ge 0$. Le soluzioni LKKT sono (calcolo al computer) $(3,4)$ con $\lambda = (0,2,2,0)$, $(1,0)$ con $\lambda$ discordi, $(4,1)$ e $(0,2)$ con $\lambda \le 0$; non ci sono punti stazionari interni ($\nabla f = 0$ solo in $(-1,-1) \notin P$). L'unico candidato minimo è $(3,4)$: **sì, è la soluzione ottima**, $f^* = -23$.

(Differenza con la simulazione del 2-12: lì il punto di Frank-Wolfe aveva moltiplicatori discordi ed era una sella; qui invece è proprio l'ottimo.)
