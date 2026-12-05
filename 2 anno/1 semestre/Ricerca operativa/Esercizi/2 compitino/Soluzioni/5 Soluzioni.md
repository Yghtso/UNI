# Soluzioni Simulazione 5 (2° compitino)

Convenzioni come nella Simulazione 1 (corso Pappalardo). Flussi nell'ordine $(x_{12}, x_{13}, x_{23}, x_{24}, x_{26}, x_{34}, x_{35}, x_{36}, x_{46}, x_{56})$. Tutti i numeri sono controllati al computer.

---

## Esercizio 1

### Base data: $T = \{(1,2), (2,3), (3,4), (3,5), (4,6)\}$, $U = \{(2,6)\}$

**Flusso.** Archi di $L$ a 0, $x_{26} = u_{26} = 4$.

| Nodo (foglia) | Bilancio | Arco di $T$ |
|---|---|---|
| 1 | $-x_{12} = -4$ | $x_{12} = 4$ |
| 2 | $4 - x_{23} - 4 = -3$ | $x_{23} = 3$ |
| 5 | $x_{35} = 5$ | $x_{35} = 5$ |
| 3 | $3 - x_{34} - 5 = -8$ | $x_{34} = 6$ |
| 4 | $6 - x_{46} = 8$ | $x_{46} = \mathbf{-2}$ |

$x = (4, 0, 3, 0, 4, 6, 5, 0, -2, 0)$: **il flusso NON è ammissibile** ($x_{46} < 0$). Il simplesso su reti non può partire da qui.

**Potenziale** (dipende solo da $T$, non da $U$):

| Arco di $T$ | verso | Potenziale |
|---|---|---|
| (1,2) | concorde | $\pi_2 = 0 + 6 = 6$ |
| (2,3) | concorde | $\pi_3 = 6 + 10 = 16$ |
| (3,4) | concorde | $\pi_4 = 16 + 5 = 21$ |
| (3,5) | concorde | $\pi_5 = 16 + 2 = 18$ |
| (4,6) | concorde | $\pi_6 = 21 + 3 = 24$ |

| Arco | Insieme | $c^\pi_{ij}$ | Bellman |
|---|---|---|---|
| (1,3) | $L$ | $7 + 0 - 16 = -9$ | violata |
| (2,4) | $L$ | $2 + 6 - 21 = -13$ | violata |
| (2,6) | $U$ | $9 + 6 - 24 = -9$ | ok |
| (3,6) | $L$ | $4 + 16 - 24 = -4$ | violata |
| (5,6) | $L$ | $7 + 18 - 24 = 1$ | ok |

| Vettore | Archi di $T$ | Archi di $U$ | Ammissibile | Degenere |
|---|---|---|---|---|
| $x = (4, 0, 3, 0, 4, 6, 5, 0, -2, 0)$ | (1,2) (2,3) (3,4) (3,5) (4,6) | (2,6) | **NO** | NO |
| $\pi = (0, 6, 16, 21, 18, 24)$ | (1,2) (2,3) (3,4) (3,5) (4,6) | (2,6) | NO | NO |

Nessuno dei due è ammissibile.

### ★ Correzione della base

Nel nodo 4 entra troppo poco: serve più flusso su $(3,4)$, quindi più flusso che arriva in 3, quindi meno flusso che esce da 2 verso 6. Si prova ogni spostamento di un arco fuori dall'albero:

| Spostamento | Effetto | Esito |
|---|---|---|
| $(2,6)$: $U \to L$ | $x_{23} = 7$, $x_{34} = 10$, $x_{46} = 2$ | **ammissibile** |
| $(1,3)$: $L \to U$ | $x_{12} = -5$ | no |
| $(2,4)$: $L \to U$ | $x_{23} = -8$ | no |
| $(3,6)$: $L \to U$ | $x_{46} = -5$ | no |
| $(5,6)$: $L \to U$ | $x_{35} = 14 > 6$ | no |

L'unica correzione è **portare $(2,6)$ in $L$**. Stesso albero, quindi stesso potenziale; ora però $(2,6) \in L$ con $c^\pi_{26} = -9$ viola Bellman anche lui.

### Due passi del simplesso (da $T$ uguale, $U = \emptyset$)

| | passo 1 | passo 2 |
|---|---|---|
| Archi di $T$ | (1,2) (2,3) (3,4) (3,5) (4,6) | (1,3) (2,3) (3,4) (3,5) (4,6) |
| Archi di $U$ | ∅ | ∅ |
| $x$ | $(4, 0, 7, 0, 0, 10, 5, 0, 2, 0)$ | $(0, 4, 3, 0, 0, 10, 5, 0, 2, 0)$ |
| costo di $x$ | 160 | 124 |
| $\pi$ | $(0, 6, 16, 21, 18, 24)$ | $(0, -3, 7, 12, 9, 15)$ |
| flusso degenere? | NO | NO |
| potenziale degenere? | NO | NO |
| $k$ (arco entrante) | (1,3) | (2,4) |
| $\vartheta^+$ | 9 | 11 |
| $\vartheta^-$ | 4 | 3 |
| $h$ (arco uscente) | (1,2) | (2,3) |

**Passo 1.**
- Violano Bellman $(1,3)$, $(2,4)$, $(2,6)$, $(3,6)$. Entra il primo, $k = (1,3)$ ($c^\pi = -9$).
- Ciclo concorde a $(1,3)$: $1 \to 3 \to 2 \to 1$. $C^+ = \{(1,3)\}$, $C^- = \{(2,3), (1,2)\}$.
- $\vartheta^+ = 9 - 0 = 9$; $\vartheta^- = \min\{7, 4\} = 4$; $\vartheta = 4$. Esce $h = (1,2)$.
- Convenienza: $160 + 4 \cdot (-9) = 124$.

**Base 1:** potenziali $\pi_3 = 7$, $\pi_2 = 7 - 10 = -3$ ($(2,3)$ discorde), $\pi_4 = 12$, $\pi_5 = 9$, $\pi_6 = 15$.

| Arco | Insieme | $c^\pi_{ij}$ | Bellman |
|---|---|---|---|
| (1,2) | $L$ | $6 + 0 + 3 = 9$ | ok |
| (2,4) | $L$ | $2 - 3 - 12 = -13$ | **violata** |
| (2,6) | $L$ | $9 - 3 - 15 = -9$ | violata |
| (3,6) | $L$ | $4 + 7 - 15 = -4$ | violata |
| (5,6) | $L$ | $7 + 9 - 15 = 1$ | ok |

**Passo 2.**
- Entra $k = (2,4)$. Ciclo concorde: $2 \to 4 \to 3 \to 2$. $C^+ = \{(2,4)\}$, $C^- = \{(3,4), (2,3)\}$.
- $\vartheta^+ = 11$; $\vartheta^- = \min\{10, 3\} = 3$; $\vartheta = 3$. Esce $h = (2,3)$.
- Convenienza: $124 + 3 \cdot (-13) = 85$.

**Dopo due passi:** $T = \{(1,3), (2,4), (3,4), (3,5), (4,6)\}$, $x = (0, 4, 0, 3, 0, 7, 5, 0, 2, 0)$, costo **85**, $\pi = (0, 10, 7, 12, 9, 15)$. Non è ottimo: violano Bellman $(1,2)$ e $(3,6)$ (entrambi $-4$).

> [!tip] Controllo
> Servono 4 passi in tutto. Ottimo $x^* = (4, 0, 0, 7, 0, 1, 5, 2, 0, 0)$, costo **61** (uguale alla PL).

---

## Esercizio 2

### a) Dijkstra

| | iter 1 | iter 2 | iter 3 | iter 4 | iter 5 | iter 6 |
|---|---|---|---|---|---|---|
| nodo visitato | 1 | 2 | 3 | 4 | 5 | 6 |
| nodo 2: $\pi$, $p$ | 6, 1 | 6, 1 | 6, 1 | 6, 1 | 6, 1 | 6, 1 |
| nodo 3: $\pi$, $p$ | 7, 1 | 7, 1 | 7, 1 | 7, 1 | 7, 1 | 7, 1 |
| nodo 4: $\pi$, $p$ | $+\infty$, −1 | 8, 2 | 8, 2 | 8, 2 | 8, 2 | 8, 2 |
| nodo 5: $\pi$, $p$ | $+\infty$, −1 | $+\infty$, −1 | 9, 3 | 9, 3 | 9, 3 | 9, 3 |
| nodo 6: $\pi$, $p$ | $+\infty$, −1 | 15, 2 | **11, 3** | 11, 3 | 11, 3 | 11, 3 |
| insieme $Q$ | 2, 3 | 3, 4, 6 | 4, 5, 6 | 5, 6 | 6 | $\emptyset$ |

- da 1: $\pi_2 = 6$, $\pi_3 = 7$.
- da 2: $\pi_3 = 7 \le 16$; $\pi_4 = 6 + 2 = 8$; $\pi_6 = 6 + 9 = 15$.
- da 3: $\pi_4 = 8 \le 12$; $\pi_5 = 7 + 2 = 9$; $\pi_6 = 7 + 4 = 11 < 15$ (**aggiornato**).
- da 4: $8 + 3 = 11$, **non** minore di 11: nessun aggiornamento (si aggiorna solo se strettamente minore).
- da 5: $9 + 7 = 16 \ge 11$.

$$T = \{(1,2),\ (1,3),\ (2,4),\ (3,5),\ (3,6)\} \qquad \pi = (0,\ 6,\ 7,\ 8,\ 9,\ 11)$$

```mermaid
flowchart LR
    A1((1)) -- "6" --> A2((2))
    A1 -- "7" --> A3((3))
    A2 -- "2" --> A4((4))
    A3 -- "2" --> A5((5))
    A3 -- "4" --> A6((6))
```

**Flusso:** $\bar x = (2, 3, 0, 1, 0, 0, 1, 1, 0, 0)$, costo $12 + 21 + 2 + 2 + 4 = 41 = 6 + 7 + 8 + 9 + 11$.

**★ Un altro albero?** Sì. Costi ridotti degli archi fuori dall'albero: $c^\pi_{23} = 9$, $c^\pi_{26} = 4$, $c^\pi_{34} = 4$, $c^\pi_{56} = 5$, ma **$c^\pi_{46} = 3 + 8 - 11 = 0$**: il cammino $1 \to 2 \to 4 \to 6$ costa anche lui 11. Sostituendo $(3,6)$ con $(4,6)$:
$$T' = \{(1,2),\ (1,3),\ (2,4),\ (3,5),\ (4,6)\} \qquad \bar x' = (3, 2, 0, 2, 0, 0, 1, 0, 1, 0)$$
con lo stesso costo 41. (È il caso "parità al momento dell'aggiornamento", che Dijkstra con il $<$ stretto non vede.)

### b) Flusso massimo

Il flusso dato $x = (7, 6, 0, 7, 0, 0, 6, 0, 7, 6 \mid 13)$ rispetta i bilanci, ma **$x_{46} = 7 > u_{46} = 6$**: **non è ammissibile**, quindi il passo del simplesso **non si può fare**.

**FFEK** dal flusso nullo:

| cammino aumentante | $\delta$ | $x$ | $v$ |
|---|---|---|---|
| 1-2-6 | 4 | $(4, 0, 0, 0, 4, 0, 0, 0, 0, 0)$ | 4 |
| 1-3-6 | 3 | $(4, 3, 0, 0, 4, 0, 0, 3, 0, 0)$ | 7 |
| 1-2-4-6 | 6 | $(10, 3, 0, 6, 4, 0, 0, 3, 6, 0)$ | 13 |
| 1-3-5-6 | 6 | $(10, 9, 0, 6, 4, 0, 6, 3, 6, 6)$ | 19 |

- Quinta ricerca: da 1 si raggiunge solo 2 ($r_{12} = 1$, $(1,3)$ è saturo); da 2 si raggiungono 3 ($r_{23} = 9$) e 4 ($r_{24} = 5$); da 3 e da 4 tutti gli archi verso 5 e 6 sono saturi ($(3,5)$, $(3,6)$, $(4,6)$). STOP.

**Taglio minimo:** $N_s = \{1, 2, 3, 4\}$, $N_t = \{5, 6\}$, capacità $u_{26} + u_{35} + u_{36} + u_{46} = 4 + 6 + 3 + 6 = 19 = v$.

> [!note] Il flusso "quasi giusto"
> Il flusso dato manda 7 su $1 \to 2 \to 4 \to 6$ e 6 su $1 \to 3 \to 5 \to 6$: è quello che si ottiene se si dimentica la capacità di $(4,6)$. Prima di fare il passo **controllare sempre $0 \le x \le u$**.

---

## Esercizio 3

$f = x_1 + x_2^2$, $g_1 = x_1^2 + x_2^2 - 4$, $g_2 = -(x_1 - 1)^2 - x_2^2 + 1$.
$\nabla f = (1, 2x_2)$, $\nabla g_1 = (2x_1, 2x_2)$, $\nabla g_2 = (-2(x_1 - 1), -2x_2)$; $H_f = \mathrm{diag}(0, 2)$, $H_{g_1} = 2I$, $H_{g_2} = -2I$.

$D$ è il disco di raggio 2 centrato nell'origine **meno** il disco aperto di raggio 1 centrato in $(1,0)$: una "luna". I due cerchi sono **tangenti internamente in $(2, 0)$**.

**Regolare?** Non si può usare Slater ($g_2$ è concava, non convessa). Si controllano i punti:
- un solo vincolo attivo: $\nabla g_1 \neq 0$ sul cerchio grande, $\nabla g_2 \neq 0$ sul cerchio piccolo: regolare;
- entrambi attivi: solo in $(2, 0)$, dove $\nabla g_1 = (4, 0)$ e $\nabla g_2 = (-2, 0)$ sono **linearmente dipendenti** (e opposti, quindi fallisce anche Mangasarian-Fromovitz).

**Il dominio non è regolare in $(2,0)$**, è regolare in tutti gli altri punti.

**Convesso o concavo?** $f$ è convessa ma $D$ non è convesso (c'è un "buco"): **né convesso né concavo**. $D$ è compatto, quindi max e min globali esistono (Weierstrass).

### Moltiplicatori e classificazione

Sistema: $1 + 2\lambda_1x_1 - 2\lambda_2(x_1 - 1) = 0$, $\ 2x_2(1 + \lambda_1 - \lambda_2) = 0$.

| $x$ | $\lambda$ | $f$ | Max glob | Max loc | Min glob | Min loc | Sella |
|---|---|---|---|---|---|---|---|
| $(-2, 0)$ | $\left(\frac14,\ 0\right)$ | $-2$ | NO | NO | **SI** | **SI** | NO |
| $(0, 0)$ | $\left(0,\ -\frac12\right)$ | 0 | NO | NO | NO | NO | **SI** |
| $(2, 0)$ | non unici (vedi ★) | 2 | NO | NO | NO | **SI** | NO |
| $\left(\frac12, \pm\frac{\sqrt{15}}2\right)$ | $(-1,\ 0)$ | $\frac{17}4$ | **SI** | **SI** | NO | NO | NO |
| $\left(\frac32, \pm\frac{\sqrt3}2\right)$ | $(0,\ 1)$ | $\frac94$ | NO | NO | NO | NO | **SI** |

- $(-2, 0)$: $1 - 4\lambda_1 = 0 \Rightarrow \lambda_1 = \frac14 \ge 0$. Minimo globale: su $D$ vale $x_1 \ge -2$ e $x_2^2 \ge 0$, quindi $f \ge -2$.
- $(0, 0)$: solo $g_2$ attivo, $\nabla g_2 = (2, 0)$: $1 + 2\lambda_2 = 0 \Rightarrow \lambda_2 = -\frac12 \le 0$, candidato massimo. $H_{xx}L = \mathrm{diag}(0,2) - \frac12(-2I) = \mathrm{diag}(1, 3)$; cono critico $d_1 = 0$: $d^TH_{xx}L\,d = 3d_2^2 > 0$. Non è massimo; non è minimo ($\lambda < 0$ in un punto regolare): **sella**.
- $\left(\frac12, \pm\frac{\sqrt{15}}2\right)$: $x_2 \neq 0 \Rightarrow \lambda_1 - \lambda_2 = -1$, con $\lambda_2 = 0$: $\lambda_1 = -1$. $H_{xx}L = \mathrm{diag}(0,2) - 2I = \mathrm{diag}(-2, 0)$; cono critico $\frac12d_1 \pm \frac{\sqrt{15}}2d_2 = 0$, $d^TH_{xx}L\,d = -2d_1^2 < 0$: massimo locale stretto. È il valore LKKT più alto: **massimo globale** (il massimo esiste e, essendo $f(2,0) = 2 < \frac{17}4$, non sta nel punto non regolare).
- $\left(\frac32, \pm\frac{\sqrt3}2\right)$: $\lambda_1 = 0 \Rightarrow \lambda_2 = 1 \ge 0$, candidato minimo. $H_{xx}L = \mathrm{diag}(0,2) + 1 \cdot (-2I) = \mathrm{diag}(-2, 0)$; cono critico $-d_1 \mp \sqrt3 d_2 = 0$, cioè $d = s(\mp\sqrt3, 1)$: $d^TH_{xx}L\,d = -6s^2 < 0$. Fallisce il secondo ordine per il minimo: **sella**.

### ★ Il punto $(2, 0)$

**Moltiplicatori.** La seconda equazione è $0 = 0$; la prima diventa $1 + 4\lambda_1 - 2\lambda_2 = 0$, cioè
$$\lambda_2 = \frac{1 + 4\lambda_1}2 \qquad \text{per ogni } \lambda_1.$$
**Non sono unici**: ce ne sono infiniti, con segni di ogni tipo: $(0, \frac12)$ entrambi $\ge 0$, $(-\frac14, 0)$ entrambi $\le 0$, $(-1, -\frac32)$, $(1, \frac52)$... Le regole "$\lambda \ge 0$ ⇒ candidato minimo, $\lambda \le 0$ ⇒ candidato massimo" **non si possono applicare**, perché valgono solo nei punti regolari. In un punto non regolare bisogna ragionare direttamente.

**È un minimo locale?** Sì. Vicino a $(2,0)$ la "luna" è una punta sottile: posto $\varepsilon = 2 - x_1 > 0$ piccolo,
- dentro il cerchio grande: $x_2^2 \le 4 - x_1^2 = 4\varepsilon - \varepsilon^2$;
- fuori dal cerchio piccolo: $x_2^2 \ge 1 - (x_1 - 1)^2 = 2\varepsilon - \varepsilon^2$.

Quindi $f = 2 - \varepsilon + x_2^2 \ge 2 - \varepsilon + 2\varepsilon - \varepsilon^2 = 2 + \varepsilon - \varepsilon^2 > 2$ per $\varepsilon$ piccolo: **$(2, 0)$ è un minimo locale** (non globale, perché $f(-2,0) = -2$).

> [!note] Morale
> In un punto non regolare un minimo può anche **non** soddisfare LKKT; qui li soddisfa, ma i moltiplicatori non dicono nulla sulla natura del punto.

---

## Esercizio 4

**È un problema di massimo.** Si scrive come minimo: $\max g = -\min(-g)$, con
$$f = -g = x_1^2 - x_1x_2 + x_2^2 - 4x_1 - 2x_2, \qquad \nabla f = (2x_1 - x_2 - 4,\ -x_1 + 2x_2 - 2), \qquad H_f = \begin{pmatrix} 2 & -1 \\ -1 & 2 \end{pmatrix} \succ 0.$$
$g$ è concava, quindi il problema di massimo è **convesso** e i punti LKKT (con il segno giusto) sono ottimi globali.

Vertici di $P$: $\left(\frac53, \frac13\right)$, $(0, 2)$, $\left(\frac{17}3, \frac73\right)$, $(2, 6)$.

$x^0 = \left(\frac52, \frac{11}2\right)$: attivo il vincolo 3 ($x_1 + x_2 = 8$). $f(x^0) = \frac74$ (cioè $g(x^0) = -\frac74$), $\nabla f(x^0) = \left(-\frac92, \frac{13}2\right)$.

> [!warning] Tranello
> Se si lavora direttamente su $g$ con la formula del minimo si va nella direzione sbagliata. Le direzioni sono quelle di $f = -g$; i valori finali si ritraducono per $g$.

### Gradiente proiettato (su $f$)

| Punto | Matrice $M$ | Matrice $H$ | Direzione | Max spostamento | Passo | Nuovo punto |
|---|---|---|---|---|---|---|
| $\left(\frac52, \frac{11}2\right)$ | $(1,\ 1)$ | $\begin{pmatrix} \frac12 & -\frac12 \\ -\frac12 & \frac12 \end{pmatrix}$ | $\left(\frac{11}2,\ -\frac{11}2\right)$ | $\frac{19}{33}$ | $\frac13$ | $\left(\frac{13}3,\ \frac{11}3\right)$ |

- $d = -H\nabla f = -\frac12\left(-\frac92 - \frac{13}2,\ \frac92 + \frac{13}2\right) = \left(\frac{11}2, -\frac{11}2\right)$.
- $\hat t$: vincolo 2: $x_1 - 2x_2 = -\frac{17}2 + \frac{33}2t \le 1 \Rightarrow t \le \frac{19}{33}$ (gli altri non bloccano).
- $\varphi(t) = \frac{363}4t^2 - \frac{121}2t + \frac74$, $\varphi'(t) = 0 \Rightarrow t = \frac13 < \frac{19}{33}$.
- $x^1 = \left(\frac{13}3, \frac{11}3\right)$, $f(x^1) = -\frac{25}3$, cioè **$g(x^1) = \frac{25}3$**.

### Frank-Wolfe (su $f$)

| Punto | Funzione obiettivo linearizzato | Sol. ottima linearizzato | Direzione | Passo | Nuovo punto |
|---|---|---|---|---|---|
| $\left(\frac52, \frac{11}2\right)$ | $-\frac92x_1 + \frac{13}2x_2$ | $\left(\frac{17}3,\ \frac73\right)$ | $\left(\frac{19}6,\ -\frac{19}6\right)$ | $\frac{11}{19}$ | $\left(\frac{13}3,\ \frac{11}3\right)$ |

- Vertici: $\left(\frac53, \frac13\right) \to -\frac{16}3$, $(0,2) \to 13$, $\left(\frac{17}3, \frac73\right) \to -\frac{31}3$, $(2,6) \to 30$. Minimo in $y = \left(\frac{17}3, \frac73\right)$.
- $\varphi(t) = \frac{361}{12}t^2 - \frac{209}6t + \frac74$, $\varphi'(t) = 0 \Rightarrow t = \frac{11}{19} \in [0,1]$.
- $x^1 = \left(\frac52 + \frac{11}6,\ \frac{11}2 - \frac{11}6\right) = \left(\frac{13}3, \frac{11}3\right)$, $g(x^1) = \frac{25}3$.

**Confronto:** i due metodi arrivano **allo stesso punto** (entrambi si muovono lungo il lato $x_1 + x_2 = 8$, nella stessa direzione).

**È ottimo?** In $\left(\frac{13}3, \frac{11}3\right)$ è attivo solo il vincolo 3, $\nabla f = (1, 1)$. LKKT per il minimo di $f$: $\nabla f + \lambda_3(1, 1) = 0 \Rightarrow \lambda_3 = -1 < 0$. **Non è ottimo** (per il massimo di $g$: $\nabla g + \lambda_3(1,1) = 0 \Rightarrow \lambda_3 = 1 > 0$, segno sbagliato per un massimo). È il massimo di $g$ **sul lato**, ma conviene staccarsi dal lato ed entrare nel poliedro.

### ★ Secondo passo del gradiente proiettato

| Punto | Matrice $M$ | Matrice $H$ | Direzione | Max spostamento | Passo | Nuovo punto |
|---|---|---|---|---|---|---|
| $\left(\frac{13}3, \frac{11}3\right)$ | $(1,\ 1)$ | $\begin{pmatrix} \frac12 & -\frac12 \\ -\frac12 & \frac12 \end{pmatrix}$ | $(0,\ 0)$ | — | — | — |
| $\left(\frac{13}3, \frac{11}3\right)$ | vuota | $I$ | $(-1,\ -1)$ | 3 | 1 | $\left(\frac{10}3,\ \frac83\right)$ |

- $d = -H\nabla f = -\frac12(0, 0) = (0,0)$. Moltiplicatore: $u = -(MM^T)^{-1}M\nabla f = -\frac12 \cdot 2 = -1 < 0$: si toglie il vincolo 3, $M$ vuota, $H = I$.
- $d = -\nabla f = (-1, -1)$. $\hat t$: vincolo 1: $-(8 - 2t) \le -2 \Rightarrow t \le 3$; vincolo 2: $-3 + t \le 1 \Rightarrow t \le 4$; vincolo 4: $-5 + t \le 2 \Rightarrow t \le 7$. $\hat t = 3$.
- $\varphi(t) = t^2 - 2t - \frac{25}3$, $t = 1 \le 3$.
- $x^2 = \left(\frac{10}3, \frac83\right)$, interno a $P$, con $\nabla f(x^2) = \left(\frac{20}3 - \frac83 - 4,\ -\frac{10}3 + \frac{16}3 - 2\right) = (0, 0)$.

**È la soluzione ottima.** Punto interno con gradiente nullo (LKKT con tutti i $\lambda = 0$) in un problema convesso: **massimo globale** di $g$, con $g^* = \frac{28}3$.
