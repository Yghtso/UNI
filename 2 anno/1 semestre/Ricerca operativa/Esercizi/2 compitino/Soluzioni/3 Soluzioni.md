# Soluzioni Simulazione 3 (2° compitino)

Convenzioni come nella Simulazione 1 (corso Pappalardo). Flussi nell'ordine $(x_{12}, x_{13}, x_{23}, x_{24}, x_{26}, x_{34}, x_{35}, x_{36}, x_{46}, x_{56})$. Tutti i numeri sono controllati al computer.

---

## Esercizio 1

### Flusso e potenziale di base

$T = \{(1,2), (2,3), (2,6), (3,4), (3,5)\}$, $U = \{(2,4), (3,6)\}$, $L = \{(1,3), (4,6), (5,6)\}$.

**Flusso.** $x_L = 0$, $x_{24} = 5$, $x_{36} = 3$.

| Nodo (foglia) | Bilancio | Arco di $T$ |
|---|---|---|
| 1 | $-x_{12} = -5$ | $x_{12} = 5$ |
| 4 | $5 + x_{34} = 7$ | $x_{34} = 2$ |
| 5 | $x_{35} = 3$ | $x_{35} = 3$ |
| 3 | $x_{23} - 2 - 3 - 3 = -4$ | $x_{23} = 4$ |
| 2 | $5 - 4 - 5 - x_{26} = -7$ | $x_{26} = 3$ |

(controllo nodo 6: $x_{26} + x_{36} = 3 + 3 = 6$ ✓)

$x = (5, 0, 4, 5, 3, 2, 3, 3, 0, 0)$, costo $35 + 12 + 20 + 6 + 18 + 9 + 12 = 112$.

**Potenziali.**

| Arco di $T$ | verso | Potenziale |
|---|---|---|
| (1,2) | concorde | $\pi_2 = 0 + 7 = 7$ |
| (2,3) | concorde | $\pi_3 = 7 + 3 = 10$ |
| (2,6) | concorde | $\pi_6 = 7 + 2 = 9$ |
| (3,4) | concorde | $\pi_4 = 10 + 9 = 19$ |
| (3,5) | concorde | $\pi_5 = 10 + 3 = 13$ |

| Arco | Insieme | $c^\pi_{ij}$ | Bellman |
|---|---|---|---|
| (1,3) | $L$ | $4 + 0 - 10 = -6$ | **violata** |
| (2,4) | $U$ | $4 + 7 - 19 = -8$ | ok |
| (3,6) | $U$ | $4 + 10 - 9 = 5$ | **violata** |
| (4,6) | $L$ | $6 + 19 - 9 = 16$ | ok |
| (5,6) | $L$ | $2 + 13 - 9 = 6$ | ok |

| Vettore | Archi di $T$ | Archi di $U$ | Ammissibile | Degenere | Ottimo |
|---|---|---|---|---|---|
| $x = (5, 0, 4, 5, 3, 2, 3, 3, 0, 0)$ | (1,2) (2,3) (2,6) (3,4) (3,5) | (2,4) (3,6) | SI | **NO** | NO |
| $\pi = (0, 7, 10, 19, 13, 9)$ | (1,2) (2,3) (2,6) (3,4) (3,5) | (2,4) (3,6) | NO | **NO** | NO |

- **Flusso non degenere**: $x_{12} = 5 < 6$, $x_{23} = 4 < 6$, $x_{26} = 3 < 10$, $x_{34} = 2 < 12$, $x_{35} = 3 < 5$ (attenzione: $x_{12} = 5$ è vicino ma non uguale a $u_{12} = 6$).
- **Potenziale non degenere**: nessun $c^\pi = 0$ fuori base.
- Flusso non degenere e potenziale non ammissibile: il flusso **non è ottimo**.

### "Due" passi del simplesso

| | passo 1 | passo 2 |
|---|---|---|
| Archi di $T$ | (1,2) (2,3) (2,6) (3,4) (3,5) | (1,2) (1,3) (2,6) (3,4) (3,5) |
| Archi di $U$ | (2,4) (3,6) | (2,4) (3,6) |
| $x$ | $(5, 0, 4, 5, 3, 2, 3, 3, 0, 0)$ | $(1, 4, 0, 5, 3, 2, 3, 3, 0, 0)$ |
| costo di $x$ | 112 | 88 |
| $\pi$ | $(0, 7, 10, 19, 13, 9)$ | $(0, 7, 4, 13, 7, 9)$ |
| flusso degenere? | NO | NO |
| potenziale degenere? | NO | **SI** |
| $k$ (arco entrante) | (1,3) | — **ottimo** |
| $\vartheta^+$ | 10 | — |
| $\vartheta^-$ | 4 | — |
| $h$ (arco uscente) | (2,3) | — |

**Passo 1.**
- Violatori: $(1,3) \in L$ e $(3,6) \in U$; entra $k = (1,3)$, $c^\pi_{13} = -6$.
- Ciclo concorde a $(1,3)$: $1 \to 3 \to 2 \to 1$. $C^+ = \{(1,3)\}$, $C^- = \{(2,3), (1,2)\}$.
- $\vartheta^+ = 10 - 0 = 10$; $\vartheta^- = \min\{4, 5\} = 4$; esce $h = (2,3)$ (si svuota).
- Convenienza: $112 + 4 \cdot (-6) = 88$.

**Nuova base:** $T = \{(1,2), (1,3), (2,6), (3,4), (3,5)\}$, $U = \{(2,4), (3,6)\}$, $x = (1, 4, 0, 5, 3, 2, 3, 3, 0, 0)$.

| Arco di $T$ | verso | Potenziale |
|---|---|---|
| (1,2) | concorde | $\pi_2 = 7$ |
| (1,3) | concorde | $\pi_3 = 4$ |
| (2,6) | concorde | $\pi_6 = 7 + 2 = 9$ |
| (3,4) | concorde | $\pi_4 = 4 + 9 = 13$ |
| (3,5) | concorde | $\pi_5 = 4 + 3 = 7$ |

| Arco | Insieme | $c^\pi_{ij}$ | Bellman |
|---|---|---|---|
| (2,3) | $L$ | $3 + 7 - 4 = 6$ | ok |
| (2,4) | $U$ | $4 + 7 - 13 = -2$ | ok |
| (3,6) | $U$ | $4 + 4 - 9 = -1$ | ok |
| (4,6) | $L$ | $6 + 13 - 9 = 10$ | ok |
| (5,6) | $L$ | $2 + 7 - 9 = 0$ | ok, **$c^\pi = 0$** |

**Passo 2: non c'è.** Bellman vale su tutti gli archi: il potenziale è ammissibile, quindi **flusso e potenziale sono ottimi** dopo un solo passo (tranello: la domanda chiede due passi, ma l'algoritmo si ferma). Costo ottimo **88**.

Ora il flusso è non degenere ($0 < x_T < u_T$) mentre il **potenziale è degenere** ($c^\pi_{56} = 0$ con $(5,6) \in L$).

### ★ Il flusso ottimo è unico?

**No.** Il potenziale ottimo è degenere su $(5,6)$: facendo entrare $(5,6)$ il costo varia di $\vartheta \cdot c^\pi_{56} = 0$.

- Ciclo concorde a $(5,6)$: $5 \to 6 \to 2 \to 1 \to 3 \to 5$. $C^+ = \{(5,6), (1,3), (3,5)\}$, $C^- = \{(2,6), (1,2)\}$.
- $\vartheta^+ = \min\{6 - 0,\ 10 - 4,\ 5 - 3\} = 2$; $\vartheta^- = \min\{3, 1\} = 1$; $\vartheta = 1 > 0$, esce $(1,2)$.
- Nuovo flusso: $x' = (0, 5, 0, 5, 2, 2, 4, 3, 0, 1)$, costo $20 + 20 + 4 + 18 + 12 + 12 + 2 = 88$. ✓

$x'$ è un altro flusso ottimo (di base, con $T' = \{(1,3), (2,6), (3,4), (3,5), (5,6)\}$, ed è anche lui non degenere). Tutti i flussi $x + s(x' - x)$ con $s \in [0,1]$ sono ottimi.

(Regola generale: se all'ottimo il flusso è non degenere e il potenziale è degenere, ci sono più flussi ottimi; se il flusso è degenere e il potenziale no, ci sono più potenziali ottimi.)

---

## Esercizio 2

### a) Dijkstra

| | iter 1 | iter 2 | iter 3 | iter 4 | iter 5 | iter 6 |
|---|---|---|---|---|---|---|
| nodo visitato | 1 | **3** | 2 | 5 | 6 | 4 |
| nodo 2: $\pi$, $p$ | 7, 1 | 7, 1 | 7, 1 | 7, 1 | 7, 1 | 7, 1 |
| nodo 3: $\pi$, $p$ | 4, 1 | 4, 1 | 4, 1 | 4, 1 | 4, 1 | 4, 1 |
| nodo 4: $\pi$, $p$ | $+\infty$, −1 | 13, 3 | **11, 2** | 11, 2 | 11, 2 | 11, 2 |
| nodo 5: $\pi$, $p$ | $+\infty$, −1 | 7, 3 | 7, 3 | 7, 3 | 7, 3 | 7, 3 |
| nodo 6: $\pi$, $p$ | $+\infty$, −1 | 8, 3 | 8, 3 | 8, 3 | 8, 3 | 8, 3 |
| insieme $Q$ | 2, 3 | 2, 4, 5, 6 | 4, 5, 6 | 4, 6 | 4 | $\emptyset$ |

- da 1: $\pi_2 = 7$, $\pi_3 = 4$.
- si estrae **3** (non 2: conta $\pi$, non l'indice): $\pi_4 = 4 + 9 = 13$, $\pi_5 = 4 + 3 = 7$, $\pi_6 = 4 + 4 = 8$.
- parità tra 2 e 5 ($\pi = 7$), estraggo 2: $\pi_3 = 4 \le 10$; $\pi_4 = 7 + 4 = 11 < 13$ (**aggiornato**, $p_4 = 2$); $\pi_6 = 8 \le 9$.
- da 5: $\pi_6 = 8 \le 9$. Da 6: niente. Da 4: $\pi_6 = 8 \le 17$.

$$T = \{(1,2),\ (1,3),\ (2,4),\ (3,5),\ (3,6)\} \qquad \pi = (0,\ 7,\ 4,\ 11,\ 7,\ 8)$$

```mermaid
flowchart LR
    A1((1)) -- "7" --> A2((2))
    A1 -- "4" --> A3((3))
    A2 -- "4" --> A4((4))
    A3 -- "3" --> A5((5))
    A3 -- "4" --> A6((6))
```

**Flusso:** $x_{24} = 1$, $x_{12} = 2$, $x_{35} = x_{36} = 1$, $x_{13} = 3$:
$$\bar x = (2,\ 3,\ 0,\ 1,\ 0,\ 0,\ 1,\ 1,\ 0,\ 0), \qquad c^T\bar x = 14 + 12 + 4 + 3 + 4 = 37 = 7 + 4 + 11 + 7 + 8.$$

### b) Flusso massimo

$x = (5, 4, 0, 3, 2, 0, 4, 0, 3, 4 \mid 9)$: bilanci ok (nodo 2: $5 = 3 + 2$; nodo 3: $4 = 4$; nodo 4: $3 = 3$; nodo 5: $4 = 4$), capacità ok, $v = 9$.

| | archi |
|---|---|
| $0 < x < u$ | (1,2) 5/6, (1,3) 4/10, (2,4) 3/5, (2,6) 2/10, (3,5) 4/5, (4,6) 3/11, (5,6) 4/6, (6,1) 9/$M$ |
| $x = u$ | nessuno |
| $x = 0$ | (2,3), (3,4), (3,6) |

**Non è possibile** fare un passo del simplesso partendo da questo $x$: gli archi con $0 < x < u$ sono **8**, più di $n - 1 = 5$, e contengono dei cicli (per esempio $2 \to 4 \to 6$ e $2 \to 6$, oppure $1 \to 2 \to 6 \to 1$). Un flusso di base ha al più $n - 1$ archi "interni" che formano una foresta: $x$ **non è un flusso di base**, quindi non è un punto di partenza per il simplesso. (Tranello: nella simulazione e nella prova il flusso dato era di base.)

**FFEK** (si può partire da qualsiasi flusso ammissibile, anche non di base):

| cammino aumentante | $\delta$ | $x$ | $v$ |
|---|---|---|---|
| 1-2-6 | 1 | $(6, 4, 0, 3, 3, 0, 4, 0, 3, 4)$ | 10 |
| 1-3-6 | 3 | $(6, 7, 0, 3, 3, 0, 4, 3, 3, 4)$ | 13 |
| 1-3-4-6 | 3 | $(6, 10, 0, 3, 3, 3, 4, 3, 6, 4)$ | 16 |

Poi $r_{12} = r_{13} = 0$: STOP. **Taglio minimo** $N_s = \{1\}$, capacità $6 + 10 = 16 = v$.

(Dal flusso nullo: 1-2-6 [6], 1-3-6 [3], 1-3-4-6 [7], stesso risultato.)

---

## Esercizio 3

$f = x_1^2 + 2x_2$, $h = x_1^2 + x_2^2 - 4 = 0$ (la circonferenza), $g = -x_2 - 1 \le 0$ ($x_2 \ge -1$). $D$ è l'arco di circonferenza con $x_2 \ge -1$.
$$\nabla f = (2x_1, 2), \quad \nabla h = (2x_1, 2x_2), \quad \nabla g = (0, -1), \quad H_f = \mathrm{diag}(2, 0),\ H_h = 2I,\ H_g = 0.$$

**Regolare?** Slater non si usa (c'è un'uguaglianza non lineare). Gradienti: $\nabla h \ne 0$ su tutta la circonferenza; dove è attivo anche $g$, cioè in $(\pm\sqrt3, -1)$: $\det\begin{pmatrix} \pm2\sqrt3 & -2 \\ 0 & -1 \end{pmatrix} = \mp2\sqrt3 \ne 0$. Linearmente indipendenti: **regolare**.

**Convesso o concavo?** $D$ non è convesso (un arco di circonferenza): né convesso né concavo. $D$ è compatto: **esistono massimo e minimo globale**.

**LKKT** ($L = f + \lambda g + \mu h$; **$\mu$ non ha segno**, conta solo $\lambda$):
$$\begin{cases} 2x_1(1 + \mu) = 0 \\ 2 - \lambda + 2\mu x_2 = 0 \end{cases}$$

| $x$ | $g$ attivo? | $\lambda$ | $\mu$ | $f$ | Max glob | Max loc | Min glob | Min loc | Sella |
|---|---|---|---|---|---|---|---|---|---|
| $(0, 2)$ | no | 0 | $-\frac12$ | 4 | NO | NO | NO | **SI** | NO |
| $(\pm\sqrt3, 1)$ | no | 0 | $-1$ | 5 | **SI** | **SI** | NO | NO | NO |
| $(\pm\sqrt3, -1)$ | sì | 4 | $-1$ | 1 | NO | NO | **SI** | **SI** | NO |

- $(0, 2)$: $g = -3 < 0 \Rightarrow \lambda = 0$; seconda equazione $2 + 4\mu = 0 \Rightarrow \mu = -\frac12$.
- $(\pm\sqrt3, 1)$: $\lambda = 0$, $x_1 \ne 0 \Rightarrow \mu = -1$; seconda: $2 - 2 = 0$ ✓.
- $(\pm\sqrt3, -1)$: $x_1 \ne 0 \Rightarrow \mu = -1$; seconda: $2 - \lambda + 2 = 0 \Rightarrow \lambda = 4 \ge 0$: candidati minimo.

**Classificazione.**
- **Globali** (compatto + regolare, quindi gli estremi globali sono tra questi punti): $f = 5$ in $(\pm\sqrt3, 1)$ è il **massimo globale**, $f = 1$ in $(\pm\sqrt3, -1)$ è il **minimo globale**.
- $(\pm\sqrt3, 1)$, secondo ordine: $H_{xx}L = H_f + \mu H_h = \mathrm{diag}(2,0) - 2I = \mathrm{diag}(0, -2)$; cono critico $\nabla h \cdot d = \pm2\sqrt3d_1 + 2d_2 = 0$, cioè $d = t(1, \mp\sqrt3)$: $d^TH_{xx}L\,d = -6t^2 < 0$. Massimo locale stretto (e globale).
- $(\pm\sqrt3, -1)$: $\lambda = 4 > 0$ e i due gradienti attivi sono indipendenti, quindi cono critico $= \{0\}$: minimo locale stretto (e globale).

**Secondo ordine in $(0, 2)$** (il punto "difficile": $\lambda = 0$ e $\mu$ non dice niente sul tipo di punto).
$$H_{xx}L = H_f + \mu H_h = \begin{pmatrix} 2 & 0 \\ 0 & 0 \end{pmatrix} - \frac12\begin{pmatrix} 2 & 0 \\ 0 & 2 \end{pmatrix} = \begin{pmatrix} 1 & 0 \\ 0 & -1 \end{pmatrix}$$
È indefinita, ma va guardata solo sul **cono critico**: $\nabla h(0,2) \cdot d = 4d_2 = 0$, cioè $d = (d_1, 0)$. Lì $d^TH_{xx}L\,d = d_1^2 > 0$: vale la condizione sufficiente, **$(0,2)$ è un minimo locale stretto**, ma non globale ($4 > 1$). Controllo diretto: sulla circonferenza vicino a $(0,2)$, $x_2 = \sqrt{4 - x_1^2} \approx 2 - x_1^2/4$, quindi $f \approx x_1^2 + 4 - x_1^2/2 = 4 + x_1^2/2 \ge 4$.

---

## Esercizio 4

$f = x_1^2 - x_1x_2 + x_2^2 - 4x_1 - 5x_2$, $\nabla f = (2x_1 - x_2 - 4,\ -x_1 + 2x_2 - 5)$, $H_f = \begin{pmatrix} 2 & -1 \\ -1 & 2 \end{pmatrix}$, definita positiva: **$f$ convessa**, problema convesso.

Vertici di $P$: $(0,0)$, $(6,0)$, $(8/3, 10/3)$ [vincoli 3, 4], $(0,2)$.

$x^0 = (1, 1)$: **interno** (nessun vincolo attivo). $f(x^0) = -8$, $\nabla f(x^0) = (-3, -4)$.

### Gradiente proiettato

| Punto | Matrice $M$ | Matrice $H$ | Direzione | Max spostamento | Passo | Nuovo punto |
|---|---|---|---|---|---|---|
| $(1, 1)$ | vuota | $I$ | $(3,\ 4)$ | $\frac47$ | $\frac47$ | $\left(\frac{19}7,\ \frac{23}7\right)$ |

- Nessun vincolo attivo: $H = I$, $d = -\nabla f = (3, 4)$ (il passo del gradiente "puro").
- $\hat t$: $A_3d = 7$, rapporto $\frac{6 - 2}7 = \frac47$; $A_4d = 5$, rapporto $\frac{4 - 1}5 = \frac35$; gli altri $A_id < 0$. $\hat t = \frac47$.
- $\varphi(t) = 13t^2 - 25t - 8$, minimo libero in $t = \frac{25}{26} > \frac47$: $\varphi$ decresce su tutto $[0, \hat t]$, quindi $t = \frac47$ e ci si ferma sul vincolo 3.
- $x^1 = \left(\frac{19}7, \frac{23}7\right)$, $f(x^1) = -\frac{884}{49} \approx -18.04$.

### Frank-Wolfe

| Punto | Funzione obiettivo linearizzato | Sol. ottima linearizzato | Direzione | Passo | Nuovo punto |
|---|---|---|---|---|---|
| $(1, 1)$ | $-3x_1 - 4x_2$ | $\left(\frac83,\ \frac{10}3\right)$ | $\left(\frac53,\ \frac73\right)$ | 1 | $\left(\frac83,\ \frac{10}3\right)$ |

- Vertici: $(0,0) \to 0$, $(6,0) \to -18$, $(0,2) \to -8$, $\left(\frac83, \frac{10}3\right) \to -\frac{64}3$: minimo nell'ultimo.
- $\varphi(t) = \frac{13}3t^2 - \frac{43}3t - 8$, minimo libero in $t = \frac{43}{26} > 1$, quindi $t = 1$. $x^1 = \left(\frac83, \frac{10}3\right)$, $f = -18$.

**Confronto:** gradiente proiettato $f \approx -18.04$, Frank-Wolfe $f = -18$: di poco meglio il gradiente proiettato.

### $(8/3, 10/3)$ è ottimo?

Attivi i vincoli 3 e 4. $\nabla f\left(\frac83, \frac{10}3\right) = \left(\frac{16 - 10 - 12}3,\ \frac{-8 + 20 - 15}3\right) = (-2,\ -1)$. LKKT: $\nabla f + \lambda_3(1,1) + \lambda_4(-1,2) = 0$:
$$\begin{cases} -2 + \lambda_3 - \lambda_4 = 0 \\ -1 + \lambda_3 + 2\lambda_4 = 0 \end{cases} \Rightarrow 3\lambda_4 = -1,\quad \lambda_4 = -\tfrac13,\quad \lambda_3 = \tfrac53.$$
(Equivalente: con $M$ = righe 3 e 4 si ha $H = 0$, $d = 0$ e $u = -(MM^T)^{-1}M\nabla f = \left(\frac53, -\frac13\right)$.)

$\lambda_4 = -\frac13 < 0$: **non è un minimo**, quindi **non è la soluzione ottima** (il gradiente proiettato toglierebbe il vincolo 4 e si muoverebbe lungo il vincolo 3, verso il basso a destra).

### ★ Secondo passo del gradiente proiettato

Da $x^1 = \left(\frac{19}7, \frac{23}7\right)$: attivo solo il vincolo 3 ($\frac{42}7 = 6$). $\nabla f(x^1) = \left(\frac{38 - 23 - 28}7,\ \frac{-19 + 46 - 35}7\right) = \left(-\frac{13}7, -\frac87\right)$.

| Punto | Matrice $M$ | Matrice $H$ | Direzione | Max spostamento | Passo | Nuovo punto |
|---|---|---|---|---|---|---|
| $\left(\frac{19}7, \frac{23}7\right)$ | $(1,\ 1)$ | $\begin{pmatrix} \frac12 & -\frac12 \\ -\frac12 & \frac12 \end{pmatrix}$ | $\left(\frac5{14},\ -\frac5{14}\right)$ | $\frac{46}5$ | $\frac13$ | $\left(\frac{17}6,\ \frac{19}6\right)$ |

- $d = -H\nabla f = -\frac12\left(-\frac{13}7 + \frac87,\ \frac{13}7 - \frac87\right) = \left(\frac5{14}, -\frac5{14}\right)$: ci si muove lungo il lato $x_1 + x_2 = 6$.
- $\hat t$: solo $A_2d = \frac5{14} > 0$ (vincolo $-x_2 \le 0$), rapporto $\frac{23/7}{5/14} = \frac{46}5$.
- $\varphi(t) = \frac{75}{196}t^2 - \frac{25}{98}t - \frac{884}{49}$, minimo in $t = \frac13 < \hat t$.
- $x^2 = \left(\frac{19}7 + \frac5{42},\ \frac{23}7 - \frac5{42}\right) = \left(\frac{17}6, \frac{19}6\right)$, $f(x^2) = -\frac{217}{12} \approx -18.083$.

**È l'ottimo.** In $x^2$ è attivo solo il vincolo 3 e $\nabla f(x^2) = \left(\frac{34 - 19 - 24}6,\ \frac{-17 + 38 - 30}6\right) = \left(-\frac32, -\frac32\right)$, quindi $d = -H\nabla f = 0$ e $u = -\frac12(1,1) \cdot \nabla f = \frac32 \ge 0$: STOP, punto LKKT con $\lambda_3 = \frac32 \ge 0$. Problema convesso $\Rightarrow$ **minimo globale**, $f^* = -\frac{217}{12}$.
