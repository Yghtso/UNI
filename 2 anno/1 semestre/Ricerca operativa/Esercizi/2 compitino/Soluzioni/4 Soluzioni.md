# Soluzioni Simulazione 4 (2° compitino)

Convenzioni come nella Simulazione 1 (corso Pappalardo). Flussi nell'ordine $(x_{12}, x_{13}, x_{23}, x_{24}, x_{26}, x_{34}, x_{35}, x_{36}, x_{46}, x_{56})$. Tutti i numeri sono controllati al computer.

---

## Esercizio 1

### Flusso e potenziale di base

$T = \{(1,3), (2,6), (3,4), (4,6), (5,6)\}$, $U = \{(3,5)\}$, $L = \{(1,2), (2,3), (2,4), (3,6)\}$.

**Flusso.** $x_L = 0$, $x_{35} = 5$.

| Nodo (foglia) | Bilancio | Arco di $T$ |
|---|---|---|
| 1 | $-x_{13} = -2$ | $x_{13} = 2$ |
| 2 | $-x_{26} = -7$ | $x_{26} = 7$ |
| 3 | $2 - x_{34} - 5 = -4$ | $x_{34} = 1$ |
| 4 | $1 - x_{46} = 0$ | $x_{46} = 1$ |
| 5 | $5 - x_{56} = 4$ | $x_{56} = 1$ |

(nodo 4 di transito: quello che entra esce. Controllo nodo 6: $7 + 1 + 1 = 9$ ✓)

$x = (0, 2, 0, 0, 7, 1, 5, 0, 1, 1)$, costo $16 + 42 + 9 + 20 + 8 + 3 = 98$.

**Potenziali.** Il nodo 6 si raggiunge da 4; i nodi 2 e 5 si raggiungono da 6, percorrendo $(2,6)$ e $(5,6)$ al contrario:

| Arco di $T$ | verso | Potenziale |
|---|---|---|
| (1,3) | concorde | $\pi_3 = 0 + 8 = 8$ |
| (3,4) | concorde | $\pi_4 = 8 + 9 = 17$ |
| (4,6) | concorde | $\pi_6 = 17 + 8 = 25$ |
| (2,6) | discorde | $\pi_2 = 25 - 6 = 19$ |
| (5,6) | discorde | $\pi_5 = 25 - 3 = 22$ |

| Arco | Insieme | $c^\pi_{ij}$ | Bellman |
|---|---|---|---|
| (1,2) | $L$ | $7 + 0 - 19 = -12$ | **violata** |
| (2,3) | $L$ | $5 + 19 - 8 = 16$ | ok |
| (2,4) | $L$ | $5 + 19 - 17 = 7$ | ok |
| (3,5) | $U$ | $4 + 8 - 22 = -10$ | ok |
| (3,6) | $L$ | $4 + 8 - 25 = -13$ | **violata** |

| Vettore | Archi di $T$ | Archi di $U$ | Ammissibile | Degenere | Ottimo |
|---|---|---|---|---|---|
| $x = (0, 2, 0, 0, 7, 1, 5, 0, 1, 1)$ | (1,3) (2,6) (3,4) (4,6) (5,6) | (3,5) | SI | NO | NO |
| $\pi = (0, 19, 8, 17, 22, 25)$ | (1,3) (2,6) (3,4) (4,6) (5,6) | (3,5) | NO | NO | NO |

Flusso non degenere e potenziale che viola Bellman: **non è ottimo**.

### Due passi del simplesso

| | passo 1 | passo 2 |
|---|---|---|
| Archi di $T$ | (1,3) (2,6) (3,4) (4,6) (5,6) | (1,2) (1,3) (2,6) (4,6) (5,6) |
| Archi di $U$ | (3,5) | (3,5) |
| $x$ | $(0, 2, 0, 0, 7, 1, 5, 0, 1, 1)$ | $(1, 1, 0, 0, 8, 0, 5, 0, 0, 1)$ |
| costo di $x$ | 98 | 86 |
| $\pi$ | $(0, 19, 8, 17, 22, 25)$ | $(0, 7, 8, 5, 10, 13)$ |
| flusso degenere? | NO | **SI** ($x_{46} = 0$) |
| potenziale degenere? | NO | NO |
| $k$ (arco entrante) | (1,2) | (3,5) |
| $\vartheta^+$ | 2 | 1 |
| $\vartheta^-$ | 1 | 1 |
| $h$ (arco uscente) | (3,4) | (1,3) |

**Passo 1: parità tra due archi uscenti.**
- Entra $k = (1,2)$ ($c^\pi_{12} = -12$).
- Ciclo concorde a $(1,2)$: $1 \to 2 \to 6 \to 4 \to 3 \to 1$. $C^+ = \{(1,2), (2,6)\}$, $C^- = \{(4,6), (3,4), (1,3)\}$.
- $\vartheta^+ = \min\{9 - 0,\ 9 - 7\} = 2$; $\vartheta^- = \min\{x_{46}, x_{34}, x_{13}\} = \min\{1, 1, 2\} = 1$; $\vartheta = 1$.
- **Si svuotano insieme $(3,4)$ e $(4,6)$.** Esce il primo in ordine lessicografico, $h = (3,4)$, che va in $L$. $(4,6)$ resta in $T$ con flusso 0: il nuovo flusso è **degenere**.
- Convenienza: $98 + 1 \cdot (-12) = 86$.

**Nuova base:** $T = \{(1,2), (1,3), (2,6), (4,6), (5,6)\}$, $x = (1, 1, 0, 0, 8, 0, 5, 0, 0, 1)$.

| Arco di $T$ | verso | Potenziale |
|---|---|---|
| (1,2) | concorde | $\pi_2 = 0 + 7 = 7$ |
| (1,3) | concorde | $\pi_3 = 0 + 8 = 8$ |
| (2,6) | concorde | $\pi_6 = 7 + 6 = 13$ |
| (4,6) | discorde | $\pi_4 = 13 - 8 = 5$ |
| (5,6) | discorde | $\pi_5 = 13 - 3 = 10$ |

| Arco | Insieme | $c^\pi_{ij}$ | Bellman |
|---|---|---|---|
| (2,3) | $L$ | $5 + 7 - 8 = 4$ | ok |
| (2,4) | $L$ | $5 + 7 - 5 = 7$ | ok |
| (3,4) | $L$ | $9 + 8 - 5 = 12$ | ok |
| (3,5) | $U$ | $4 + 8 - 10 = 2$ | **violata** |
| (3,6) | $L$ | $4 + 8 - 13 = -1$ | violata |

**Passo 2: parità tra tre archi.**
- Entra $k = (3,5) \in U$ ($c^\pi_{35} = 2 > 0$, viene prima di $(3,6)$), caso 2.
- Ciclo discorde a $(3,5)$ (da 5 verso 3): $5 \to 3 \to 1 \to 2 \to 6 \to 5$. $C^+ = \{(1,2), (2,6)\}$, $C^- = \{(3,5), (1,3), (5,6)\}$.
- $\vartheta^+ = \min\{9 - 1,\ 9 - 8\} = 1$; $\vartheta^- = \min\{5, 1, 1\} = 1$; $\vartheta = 1$.
- **Si bloccano in tre**: $(2,6)$ si satura, $(1,3)$ e $(5,6)$ si svuotano. Esce il primo in ordine lessicografico, $h = (1,3)$ (in $L$); $(3,5)$ entra in $T$; $(2,6)$ resta in $T$ satura e $(5,6)$ resta in $T$ vuota.
- Convenienza: $86 - 1 \cdot 2 = 84$.

**Dopo due passi:** $T = \{(1,2), (2,6), (3,5), (4,6), (5,6)\}$, $U = \emptyset$,
$$x = (2,\ 0,\ 0,\ 0,\ 9,\ 0,\ 4,\ 0,\ 0,\ 0) \qquad \text{costo } 84 \qquad \pi = (0, 7, 6, 5, 10, 13)$$
Flusso **molto degenere**: in $T$ ci sono $x_{26} = 9 = u_{26}$, $x_{46} = 0$, $x_{56} = 0$. Il potenziale non è degenere e viola Bellman su $(3,6)$ ($c^\pi = -3$).

> [!tip] Controllo
> Il passo 3 è degenere ($k = (3,6)$, $\vartheta = 0$, esce $(5,6)$); al passo 4 entra $(1,3)$ con $\vartheta = 2$. L'ottimo è $x^* = (0, 2, 0, 0, 7, 0, 4, 2, 0, 0)$ con costo **82** (uguale alla PL).

---

## Esercizio 2

### a) Dijkstra

| | iter 1 | iter 2 | iter 3 | iter 4 | iter 5 | iter 6 |
|---|---|---|---|---|---|---|
| nodo visitato | 1 | 2 | 3 | 4 | 5 | 6 |
| nodo 2: $\pi$, $p$ | 7, 1 | 7, 1 | 7, 1 | 7, 1 | 7, 1 | 7, 1 |
| nodo 3: $\pi$, $p$ | 8, 1 | 8, 1 | 8, 1 | 8, 1 | 8, 1 | 8, 1 |
| nodo 4: $\pi$, $p$ | $+\infty$, −1 | 12, 2 | 12, 2 | 12, 2 | 12, 2 | 12, 2 |
| nodo 5: $\pi$, $p$ | $+\infty$, −1 | $+\infty$, −1 | 12, 3 | 12, 3 | 12, 3 | 12, 3 |
| nodo 6: $\pi$, $p$ | $+\infty$, −1 | 13, 2 | **12, 3** | 12, 3 | 12, 3 | 12, 3 |
| insieme $Q$ | 2, 3 | 3, 4, 6 | 4, 5, 6 | 5, 6 | 6 | $\emptyset$ |

- da 1: $\pi_2 = 7$, $\pi_3 = 8$.
- da 2: $\pi_3 = 8 \le 12$; $\pi_4 = 7 + 5 = 12$; $\pi_6 = 7 + 6 = 13$.
- da 3: $\pi_4 = 12 \le 17$; $\pi_5 = 8 + 4 = 12$; $\pi_6 = 8 + 4 = 12 < 13$ (**aggiornato**, $p_6 = 3$).
- **parità a tre** (4, 5, 6 tutti a 12): estraggo 4: $\pi_6 = 12 \le 20$. Poi 5: $\pi_6 = 12 \le 15$. Poi 6.

$$T = \{(1,2),\ (1,3),\ (2,4),\ (3,5),\ (3,6)\} \qquad \pi = (0,\ 7,\ 8,\ 12,\ 12,\ 12)$$

```mermaid
flowchart LR
    A1((1)) -- "7" --> A2((2))
    A1 -- "8" --> A3((3))
    A2 -- "5" --> A4((4))
    A3 -- "4" --> A5((5))
    A3 -- "4" --> A6((6))
```

**Flusso:** $x_{24} = x_{35} = x_{36} = 1$, $x_{12} = 2$, $x_{13} = 3$: $\bar x = (2, 3, 0, 1, 0, 0, 1, 1, 0, 0)$, costo $14 + 24 + 5 + 4 + 4 = 51 = 7 + 8 + 12 + 12 + 12$.

**È unico?** Sì. Le parità nell'*estrazione* dei nodi non c'entrano: l'albero non è unico solo se un arco fuori dall'albero ha costo ridotto nullo ($\pi_j = \pi_i + c_{ij}$, cioè un secondo cammino minimo). Qui $c^\pi_{23} = 4$, $c^\pi_{26} = 1$, $c^\pi_{34} = 5$, $c^\pi_{46} = 8$, $c^\pi_{56} = 3$: tutti $> 0$, quindi l'albero dei cammini minimi è **unico**.

### b) Flusso massimo

$x = (9, 5, 0, 9, 0, 0, 5, 0, 9, 5 \mid 14)$: bilanci ok, capacità ok, $v = 14$.

| | archi |
|---|---|
| $0 < x < u$ | (1,3) 5/14, (2,4) 9/10, (4,6) 9/10, (5,6) 5/8, (6,1) 14/$M$ |
| $x = u$ | (1,2) 9/9, (3,5) 5/5 |
| $x = 0$ | (2,3), (2,6), (3,4), (3,6) |

5 archi interni che formano un albero ($1-3$, $1-6$, $6-4$, $6-5$, $4-2$): flusso di base non degenere, il passo **si può fare**.

**Potenziali:** $\pi_3 = 0$ (da $(1,3)$); $\pi_6 = \pi_1 - (-1) = 1$; poi $\pi_4 = \pi_5 = 1$ (da $(4,6)$, $(5,6)$ al contrario) e $\pi_2 = 1$ (da $(2,4)$ al contrario):
$$\pi = (0,\ 1,\ 0,\ 1,\ 1,\ 1)$$
Il potenziale "propone" il taglio $N_s = \{1, 3\}$ (nodi con $\pi = 0$), di capacità $u_{12} + u_{34} + u_{35} + u_{36} = 9 + 3 + 5 + 5 = 22$.

| Arco | Insieme | $c^\pi_{ij} = \pi_i - \pi_j$ | Bellman |
|---|---|---|---|
| (1,2) | $U$ | $-1$ | ok |
| (2,3) | $L$ | $1$ | ok |
| (2,6) | $L$ | $0$ | ok (potenziale degenere) |
| (3,4) | $L$ | $-1$ | **violata** (prima) |
| (3,5) | $U$ | $-1$ | ok |
| (3,6) | $L$ | $-1$ | violata |

- Entra $k = (3,4)$, ciclo concorde $3 \to 4 \to 6 \to 1 \to 3$: $C^+ = \{(3,4), (4,6), (6,1), (1,3)\}$, $C^- = \emptyset$.
- $\vartheta^+ = \min\{3 - 0,\ 10 - 9,\ M - 14,\ 14 - 5\} = 1$: esce $(4,6)$, che si satura.
- $x = (9, 6, 0, 9, 0, 1, 5, 0, 10, 5 \mid 15)$, **$v = 15$**.

**FFEK** dal flusso dato:

| cammino aumentante | $\delta$ | $x$ | $v$ |
|---|---|---|---|
| 1-3-6 | 5 | $(9, 10, 0, 9, 0, 0, 5, 5, 9, 5)$ | 19 |
| 1-3-4-6 | 1 | $(9, 11, 0, 9, 0, 1, 5, 5, 10, 5)$ | 20 |
| 1-3-4-2-6 | 2 | $(9, 13, 0, 7, 2, 3, 5, 5, 10, 5)$ | 22 |

- Primo cammino: $(1,2)$ è saturo, si parte per forza da 3.
- Terzo cammino: da 4 non si va a 6 ($(4,6)$ saturo) ma si torna **indietro su $(2,4)$** ($r_{42} = 9$) e da 2 si va a 6 ($r_{26} = 9$). $\delta = \min\{3, 2, 9, 9\} = 2$, limitato da $r_{34} = 3 - 1 = 2$.
- Quarta ricerca: da 1 si raggiunge solo 3 ($r_{13} = 1$); da 3 tutti gli archi uscenti sono saturi ($(3,4)$, $(3,5)$, $(3,6)$) e l'unico arco entrante con flusso è $(1,3)$. STOP.

**Taglio minimo:** $N_s = \{1, 3\}$, $N_t = \{2, 4, 5, 6\}$, capacità $u_{12} + u_{34} + u_{35} + u_{36} = 9 + 3 + 5 + 5 = 22 = v$. Tranello: **non è $\{1\}$** (che vale $9 + 14 = 23$).

(Dal flusso nullo: 1-2-6 [9], 1-3-6 [5], 1-3-4-6 [3], 1-3-5-6 [5], stesso taglio.)

### ★ c) Quale capacità aumentare

Gli archi che escono dal taglio minimo $\{1,3\}$ sono $(1,2), (3,4), (3,5), (3,6)$. Il secondo taglio migliore è $\{1\}$, con capacità 23 (archi $(1,2)$, $(1,3)$).

- **+1:** aumentando di 1 uno qualsiasi tra $(1,2), (3,4), (3,5), (3,6)$ il taglio $\{1,3\}$ passa a 23 e il flusso massimo diventa **23**. Gli altri archi non servono (il taglio $\{1,3\}$ resta a 22).
- **+3:** per $(3,4), (3,5), (3,6)$ il flusso massimo si ferma a **23**, perché ora comanda il taglio $\{1\}$ (che non contiene quegli archi). Solo $(1,2)$, che sta in **entrambi** i tagli, porta il flusso a **25** (ora il taglio $\{1,3\}$ vale 25 e $\{1\}$ vale 26).

(Verificato ricalcolando il flusso massimo per ogni arco e ogni aumento.)

---

## Esercizio 3

$f = x_1^2 + x_2$, $g_1 = x_1^2 + x_2^2 - 4$, $g_2 = x_2 - 1$. $\nabla f = (2x_1, 1)$, $\nabla g_1 = (2x_1, 2x_2)$, $\nabla g_2 = (0, 1)$, $H_f = \mathrm{diag}(2, 0)$, $H_{g_1} = 2I$.

**Regolare?** Sì, Slater: $g_1, g_2$ convesse e $g(0,0) = (-4, -1) < 0$. $D$ è convesso e compatto.

**Convesso o concavo?** $f$ convessa ($H_f \succeq 0$): il **minimo è un problema convesso**; il massimo non è concavo.

### ★ Soluzioni del sistema LKKT

$$\begin{cases} 2x_1(1 + \lambda_1) = 0 \\ 1 + 2\lambda_1x_2 + \lambda_2 = 0 \\ \lambda_1(x_1^2 + x_2^2 - 4) = 0,\quad \lambda_2(x_2 - 1) = 0 \\ x \in D \end{cases}$$

1. **$\lambda_1 = \lambda_2 = 0$** (nessun vincolo attivo): la seconda dà $1 = 0$. Nessuna soluzione.
2. **$\lambda_1 \ne 0$, $\lambda_2 = 0$** (solo il cerchio): dalla prima $x_1 = 0$ oppure $\lambda_1 = -1$.
   - $x_1 = 0$: $x_2 = \pm2$. $(0, 2)$ non è ammissibile ($x_2 \le 1$). $(0, -2)$: $1 - 4\lambda_1 = 0 \Rightarrow \lambda_1 = \frac14$.
   - $\lambda_1 = -1$: $1 - 2x_2 = 0 \Rightarrow x_2 = \frac12$, $x_1^2 = 4 - \frac14 = \frac{15}4$: $\left(\pm\frac{\sqrt{15}}2, \frac12\right)$, ammissibili.
3. **$\lambda_1 = 0$, $\lambda_2 \ne 0$** (solo la retta): $x_2 = 1$, $x_1 = 0$, $\lambda_2 = -1$: $(0, 1)$, ammissibile ($0 + 1 < 4$).
4. **Entrambi attivi:** $x_2 = 1$, $x_1 = \pm\sqrt3$; dalla prima $\lambda_1 = -1$; dalla seconda $1 - 2 + \lambda_2 = 0 \Rightarrow \lambda_2 = 1$.

| $x$ | $\lambda$ | $f$ | Max glob | Max loc | Min glob | Min loc | Sella |
|---|---|---|---|---|---|---|---|
| $(0, -2)$ | $\left(\frac14,\ 0\right)$ | $-2$ | NO | NO | **SI** | **SI** | NO |
| $\left(\pm\frac{\sqrt{15}}2,\ \frac12\right)$ | $(-1,\ 0)$ | $\frac{17}4$ | **SI** | **SI** | NO | NO | NO |
| $(0, 1)$ | $(0,\ -1)$ | 1 | NO | NO | NO | NO | **SI** |
| $(\pm\sqrt3,\ 1)$ | $(-1,\ 1)$ | 4 | NO | NO | NO | NO | **SI** |

- $(0,-2)$: $\lambda \ge 0$ e problema di minimo convesso: **minimo globale**.
- Massimo globale: esiste (compatto) ed è una soluzione LKKT (regolare); il valore più alto è $\frac{17}4$ in $\left(\pm\frac{\sqrt{15}}2, \frac12\right)$. (Secondo ordine: $H_{xx}L = \mathrm{diag}(2,0) - 2I = \mathrm{diag}(0, -2)$, cono critico $\sqrt{15}d_1 + d_2 = 0$ (a meno del segno), $d^TH_{xx}L\,d = -2d_2^2 < 0$: massimo locale stretto.)
- $(0, 1)$: $\lambda \le 0$, candidato massimo. $H_{xx}L = H_f = \mathrm{diag}(2, 0)$ ($g_2$ è lineare); cono critico $d_2 = 0$: $d^TH_{xx}L\,d = 2d_1^2 > 0$. Fallisce la condizione per il massimo: **sella** (lungo la retta $x_2 = 1$, $f = x_1^2 + 1$ cresce; scendendo verso il basso $f$ cala).
- $(\pm\sqrt3, 1)$: moltiplicatori **discordi**: **sella**.

---

## Esercizio 4

$f = -x_1^2 + 4x_1 - x_2$, $\nabla f = (-2x_1 + 4,\ -1)$, $H_f = \mathrm{diag}(-2, 0)$: semidefinita negativa, **$f$ concava**.

Vertici di $P$: $(1,0)$, $(4,1)$, $(3,4)$, $(0,2)$ (lo stesso poliedro della Simulazione 1).

$x^0 = \left(\frac72, \frac52\right)$: attivo il vincolo 2 ($\frac{21}2 + \frac52 = 13$). $f(x^0) = -\frac{49}4 + 14 - \frac52 = -\frac34$, $\nabla f(x^0) = (-3, -1)$.

### Gradiente proiettato

| Punto | Matrice $M$ | Matrice $H$ | Direzione | Max spostamento | Passo | Nuovo punto |
|---|---|---|---|---|---|---|
| $\left(\frac72, \frac52\right)$ | $(3,\ 1)$ | $\begin{pmatrix} \frac1{10} & -\frac3{10} \\ -\frac3{10} & \frac9{10} \end{pmatrix}$ | $(0,\ 0)$ | — | — | STOP |

- $d = -H\nabla f = -\left(-\frac3{10} + \frac3{10},\ \frac9{10} - \frac9{10}\right) = (0, 0)$: **$\nabla f$ è perpendicolare al lato**, la proiezione è nulla.
- Moltiplicatore: $u = -(MM^T)^{-1}M\nabla f = -\frac1{10}(-9 - 1) = 1 \ge 0$. **L'algoritmo si ferma**: $x^0$ è un punto LKKT (stazionario).

### Frank-Wolfe

| Punto | Funzione obiettivo linearizzato | Sol. ottima linearizzato | Direzione | Passo | Nuovo punto |
|---|---|---|---|---|---|
| $\left(\frac72, \frac52\right)$ | $-3x_1 - x_2$ | $(4, 1)$ oppure $(3, 4)$ | $\left(\frac12,\ -\frac32\right)$ | – | STOP |

- Vertici: $(1,0) \to -3$, $(4,1) \to -13$, $(3,4) \to -13$, $(0,2) \to -2$. **Parità**: tutto il lato $3x_1 + x_2 = 13$ è ottimo per il linearizzato (anche $x^0$ vale $-13$). Si prende un vertice ottimo, per esempio $y^0 = (4, 1)$.
- La direzione $d = \left(\frac12, -\frac32\right)$ ha $\nabla f(x^0) \cdot d = -\frac32 + \frac32 = 0$. Il criterio di arresto di Frank-Wolfe per il minimo è $\nabla f(x^0)\cdot(y^0 - x^0) \ge 0$: qui vale $= 0$, quindi $x^0$ è **ottimo per il linearizzato** (anche $x^0$ stesso vale $-13$) e soddisfa le condizioni LKKT. **L'algoritmo si ferma.**
- Attenzione (tranello): la parità non dice che $x^0$ sia un minimo. Se si facesse comunque il passo, $\varphi(t) = f(x^0 + td) = -\frac{t^2}4 - \frac34$ è concava e decrescente su $[0,1]$ e porterebbe a $(4,1)$ con $f = -1 < -\frac34$ (lo stesso verso $(3,4)$ per simmetria). Questo non fa parte dell'algoritmo, ma mostra che $x^0$ è un punto LKKT **che non è un minimo locale** (vedi sotto).

**Confronto:** entrambi i metodi **si fermano** in $x^0$ (gradiente proiettato con $d = 0$ e $u \ge 0$, Frank-Wolfe con $\nabla f \cdot d = 0$): da soli non bastano a dire se $x^0$ è ottimo.

### ★ $(7/2, 5/2)$ è un minimo locale? Soluzione ottima

**Non è un minimo locale.** È un punto LKKT con $\lambda_2 = 1 > 0$, ma $f$ non è convessa e va controllato il secondo ordine: i vincoli sono lineari, quindi $H_{xx}L = H_f = \mathrm{diag}(-2, 0)$; cono critico $\nabla g_2 \cdot d = 3d_1 + d_2 = 0$, cioè $d = t(1, -3)$: $d^TH_{xx}L\,d = -2t^2 < 0$. La condizione necessaria del secondo ordine per il minimo **fallisce**: è una **sella** (lungo il lato $f$ scende da entrambe le parti, entrando nel poliedro sale). Morale: il gradiente proiettato si ferma su punti stazionari, non per forza su minimi.

**Soluzione ottima.** $f$ è **concava**, quindi il minimo su un poliedro limitato sta in un **vertice**. Basta confrontare: $f(1,0) = 3$, $f(4,1) = -1$, $f(3,4) = -1$, $f(0,2) = -2$. Minimo globale **$(0, 2)$**, $f^* = -2$ (LKKT con $\lambda_3 = \frac34$, $\lambda_4 = \frac54 \ge 0$).
