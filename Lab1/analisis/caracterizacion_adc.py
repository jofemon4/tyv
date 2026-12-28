"""
Caracterización del ADC del ATmega328P (Arduino UNO) - Práctica 1
=================================================================

Un único script que lee las medidas guardadas en ../outputs/ y calcula
todos los parámetros que pide la práctica. Saca:
  - una tabla de resultados por pantalla y en outputs/informe/resultados.md
  - las gráficas para el informe en outputs/informe/

Hay cuatro bloques, uno por cada tipo de medida:

  1. BARRIDO DC   (medidas_adc_arduino.csv)
     Rampa de 0 a 5 V en pasos de 10 mV, una lectura por punto.
     -> linealidad (R2), offset, ganancia, error absoluto, Vref real.

  2. HISTOGRAMA DE SENOIDE   (barrido_frecuencia_*.csv, f < 100 kHz)
     Se juntan todas las muestras de las senoides lentas y se cuenta
     cuántas veces sale cada código. Una senoide no pasa el mismo tiempo
     en todos los niveles (pasa más tiempo cerca de los picos), así que
     se corrige con la forma teórica de la senoide (función arcoseno).
     -> DNL, INL y códigos perdidos.
     Este método es el estándar para la DNL: el barrido DC no sirve
     porque su paso (10 mV) es mayor que 1 LSB (4,9 mV).

  3. RUIDO   (ráfagas de los barridos a f <= 2 kHz)
     A cada ráfaga se le ajusta una senoide perfecta. Lo que sobra
     (residuo) es ruido + distorsión del ADC.
     -> ruido rms en LSB, SINAD y ENOB (número efectivo de bits).

  4. ANCHO DE BANDA   (barridos que llegan a >= 500 kHz)
     Amplitud de la senoide leída frente a la frecuencia, normalizada
     a la de baja frecuencia.
     -> frecuencia de corte a -3 dB (y a -6 dB, la "mitad" de la ayuda).
     Ojo: el Arduino muestrea a ~8,9 kSPS, así que por encima de ~4,5 kHz
     la senoide sale con aliasing (submuestreo). La AMPLITUD se sigue
     midiendo bien, que es lo que importa aquí.

Uso:  python caracterizacion_adc.py
"""

from pathlib import Path
import glob

import matplotlib
matplotlib.use("Agg")              # guarda las figuras sin abrir ventanas
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd

# ---------------------------------------------------------------------------
# Constantes
# ---------------------------------------------------------------------------
N_BITS = 10
N_CODES = 2 ** N_BITS              # 1024 códigos (0..1023)
VREF_NOM = 5.0                     # Vref = Vcc nominal (V)
LSB_NOM = VREF_NOM / N_CODES       # 1 LSB nominal = 4,883 mV

# Datasheet ATmega328P, tabla 29-15 (Vref = Vcc = 4 V, reloj ADC 200 kHz)
DATASHEET = {
    "abs": 2.0,      # LSB  (exactitud absoluta)
    "inl": 0.5,      # LSB
    "dnl": 0.25,     # LSB
    "gain": 2.0,     # LSB
    "offset": 2.0,   # LSB
    "bw": 38.5e3,    # Hz   (Input Bandwidth)
}

BASE = Path(__file__).resolve().parent.parent
DATA = BASE / "outputs"
FIG = DATA / "informe"
FIG.mkdir(parents=True, exist_ok=True)

plt.rcParams.update({"figure.figsize": (8, 4.5), "axes.grid": True,
                     "grid.linestyle": "--", "grid.alpha": 0.5})


def guardar(fig, nombre):
    fig.tight_layout()
    fig.savefig(FIG / nombre, dpi=150)
    plt.close(fig)


def cargar_barridos_frecuencia():
    """Junta todos los barrido_frecuencia_*.csv en un DataFrame.
    Añade la columna 'fichero' para saber de qué barrido viene cada fila."""
    trozos = []
    for f in sorted(glob.glob(str(DATA / "barrido_frecuencia_*.csv"))):
        d = pd.read_csv(f, sep=";")
        d["fichero"] = Path(f).stem
        trozos.append(d)
    return pd.concat(trozos, ignore_index=True)


# ===========================================================================
# 1. BARRIDO DC
# ===========================================================================
def analisis_dc():
    d = pd.read_csv(DATA / "medidas_adc_arduino.csv", sep=";")
    d["ADC_Code"] = pd.to_numeric(d["ADC_Code"], errors="coerce")
    d = d.dropna()
    v = d["V_Generador"].to_numpy()
    code = d["ADC_Code"].to_numpy()

    # --- Linealidad: recta de ajuste y R2 -------------------------------
    m, b = np.polyfit(v, code, 1)              # code = m*V + b
    ajuste = m * v + b
    r2 = 1 - np.sum((code - ajuste) ** 2) / np.sum((code - code.mean()) ** 2)

    # --- Vref real ------------------------------------------------------
    # El ATmega convierte code = Vin * 1024 / Vref, así que la pendiente
    # ideal es 1024/Vref. De la pendiente medida sacamos la Vref real.
    vref_real = N_CODES / m

    # --- Offset (método de la ayuda: transición 0 -> 1) -----------------
    # Idealmente el código pasa de 0 a 1 cuando Vin = 1 LSB.
    # Con pasos de 10 mV solo sabemos que la transición está entre el
    # último punto con código 0 y el primero con código > 0.
    v_ult_0 = v[code == 0].max()
    v_pri_1 = v[code > 0].min()
    t01 = (v_ult_0 + v_pri_1) / 2              # estimación: punto medio
    incert = (v_pri_1 - v_ult_0) / 2
    offset_lsb = (t01 - LSB_NOM) / LSB_NOM      # >0: hace falta más tensión
    offset_lsb_err = incert / LSB_NOM
    offset_ajuste_lsb = -b                      # mismo dato, desde la recta

    # --- Ganancia -------------------------------------------------------
    # El método de la ayuda usa la transición 1022 -> 1023, pero no se
    # alcanza: a 5 V el ADC solo llega a code_max. Se usa la pendiente.
    m_ideal = N_CODES / VREF_NOM               # 204,8 códigos/V
    gain_pct = (m / m_ideal - 1) * 100
    gain_lsb = (m / m_ideal - 1) * N_CODES      # error a fondo de escala

    # --- Error absoluto -------------------------------------------------
    # Diferencia con el ADC ideal (code = floor(Vin*1024/Vref)).
    ideal_nom = np.clip(np.floor(v / LSB_NOM), 0, N_CODES - 1)
    ideal_real = np.clip(np.floor(v * N_CODES / vref_real), 0, N_CODES - 1)
    err_nom = code - ideal_nom
    err_real = code - ideal_real

    # Dispersión respecto a la recta: ruido + no linealidad (1 lectura/punto)
    resid = code - ajuste

    r = dict(
        n=len(v), m=m, b=b, r2=r2, vref_real=vref_real, code_max=int(code.max()),
        t01=t01, incert=incert, offset_lsb=offset_lsb,
        offset_lsb_err=offset_lsb_err, offset_ajuste_lsb=offset_ajuste_lsb,
        gain_pct=gain_pct, gain_lsb=gain_lsb,
        abs_nom=np.abs(err_nom).max(), abs_real=np.abs(err_real).max(),
        resid_std=resid.std(), resid_max=np.abs(resid).max(),
    )

    # --- Gráficas -------------------------------------------------------
    fig, ax = plt.subplots()
    ax.plot(v, code, ".", ms=3, label="Medido")
    ax.plot(v, m_ideal * v, "k--", lw=1, label="Ideal (Vref = 5,00 V)")
    ax.plot(v, ajuste, "r-", lw=1,
            label=f"Ajuste: {m:.1f}·V {b:+.1f}  (R² = {r2:.5f})")
    ax.set(xlabel="Tensión de entrada (V)", ylabel="Código ADC",
           title="Función de transferencia (barrido DC, paso 10 mV)")
    ax.legend()
    guardar(fig, "01_transferencia.png")

    fig, ax = plt.subplots()
    ax.plot(v, err_nom, ".", ms=3, label="Respecto a ADC ideal con Vref = 5,00 V")
    ax.plot(v, err_real, ".", ms=3,
            label=f"Respecto a ADC ideal con Vref = {vref_real:.2f} V")
    ax.axhline(0, color="k", lw=0.8)
    ax.set(xlabel="Tensión de entrada (V)", ylabel="Error (LSB)",
           title="Error absoluto (barrido DC)")
    ax.legend()
    guardar(fig, "02_error_absoluto.png")
    return r


# ===========================================================================
# 2. HISTOGRAMA DE SENOIDE -> DNL, INL, códigos perdidos
# ===========================================================================
def analisis_histograma(df):
    # Solo frecuencias bajas, donde la amplitud es plana (< 0,1 dB de caída)
    c = df.loc[df["freq_hz"] < 100e3, "adc_code"].to_numpy()

    # Quitamos lecturas basura (alguna ráfaga leyó códigos ~4, fuera del
    # rango de la senoide de 2 Vpp centrada en 2,5 V): nos quedamos con el
    # 99,98 % central de las muestras
    lo, hi = np.percentile(c, [0.01, 99.99])
    c = c[(c >= lo) & (c <= hi)]

    hist = np.bincount(c, minlength=N_CODES).astype(float)

    # Rango útil: en los picos de la senoide el ruido "difumina" el borde
    # del histograma y el método deja de ser fiable. Nos quedamos con los
    # códigos que tienen al menos la mitad de muestras que el código
    # típico, y quitamos 3 más por cada lado por seguridad.
    llenos = np.where(hist >= 0.5 * np.median(hist[hist > 0]))[0]
    k_min, k_max = llenos.min() + 3, llenos.max() - 3
    codigos = np.arange(k_min, k_max + 1)

    # Método arcoseno: con la frecuencia acumulada C_k, el nivel de
    # transición normalizado es T_k = -cos(pi * C_k). La anchura de cada
    # código es la diferencia entre transiciones consecutivas.
    acum = np.cumsum(hist) / hist.sum()
    trans = -np.cos(np.pi * acum)
    anchura = trans[codigos] - trans[codigos - 1]
    anchura /= anchura.mean()                  # anchura media = 1 LSB
    dnl = anchura - 1

    # INL: suma de las DNL, quitando la recta entre extremos (endpoint)
    inl = np.cumsum(dnl)
    inl -= np.linspace(inl[0], inl[-1], len(inl))

    perdidos = codigos[hist[codigos] == 0]

    r = dict(n=len(c), k_min=int(k_min), k_max=int(k_max),
             dnl_min=dnl.min(), dnl_max=dnl.max(),
             inl_min=inl.min(), inl_max=inl.max(),
             perdidos=len(perdidos), min_hits=int(hist[codigos].min()))

    fig, ax = plt.subplots()
    ax.plot(codigos, dnl, lw=0.8)
    ax.axhline(DATASHEET["dnl"], color="r", ls=":", label="Datasheet ±0,25 LSB")
    ax.axhline(-DATASHEET["dnl"], color="r", ls=":")
    ax.set(xlabel="Código ADC", ylabel="DNL (LSB)", ylim=(-0.5, 0.5),
           title=f"DNL - histograma de senoide ({len(c):,} muestras)".replace(",", "."))
    ax.legend()
    guardar(fig, "03_dnl.png")

    fig, ax = plt.subplots()
    ax.plot(codigos, inl, lw=0.8)
    ax.axhline(DATASHEET["inl"], color="r", ls=":", label="Datasheet ±0,5 LSB")
    ax.axhline(-DATASHEET["inl"], color="r", ls=":")
    ax.set(xlabel="Código ADC", ylabel="INL (LSB)", ylim=(-1, 1),
           title="INL - histograma de senoide (recta entre extremos)")
    ax.legend()
    guardar(fig, "04_inl.png")
    return r


# ===========================================================================
# 3. RUIDO -> ajuste de senoide por ráfaga
# ===========================================================================
def ajusta_senoide(y, f, fs):
    """Ajusta y = A·sin + B·cos + C por mínimos cuadrados.
    La frecuencia real puede diferir un poco de la nominal (reloj del
    Arduino), así que se prueba un pequeño rango y se queda la mejor."""
    t = np.arange(len(y)) / fs
    mejor = None
    for ff in f * np.linspace(0.995, 1.005, 41):
        M = np.column_stack([np.sin(2 * np.pi * ff * t),
                             np.cos(2 * np.pi * ff * t), np.ones_like(t)])
        p, *_ = np.linalg.lstsq(M, y, rcond=None)
        resid = y - M @ p
        if mejor is None or resid.std() < mejor[0].std():
            mejor = (resid, np.hypot(p[0], p[1]))
    return mejor                                # (residuo, amplitud de pico)


F_RUIDO_MAX = 300      # Hz: por encima el residuo crece por el error de frecuencia del ajuste


def analisis_ruido(df):
    # Se ajustan todas las ráfagas hasta 2 kHz para ver cómo cambia el
    # residuo con la frecuencia, pero el ruido se calcula solo con las
    # de f <= 300 Hz. Por encima, el residuo crece sobre todo porque la
    # frecuencia se busca en pasos del 0,025 % y la real difiere ~0,01 % de
    # la nominal: es un error del ajuste, no ruido del ADC.
    lentas = df[df["freq_hz"] <= 2e3]
    residuos, amplitudes, por_freq = [], [], []
    for _, g in lentas.groupby(["fichero", "freq_hz", "burst_idx"]):
        y = g["adc_code"].to_numpy(float)
        f = g["freq_hz"].iloc[0]
        resid, amp = ajusta_senoide(y, f, g["fs_burst_hz"].iloc[0])
        if np.abs(resid).max() > 50:            # ráfaga con lecturas basura
            continue
        por_freq.append((f, resid.std()))
        if f <= F_RUIDO_MAX:
            residuos.append(resid)
            amplitudes.append(amp)

    resid = np.concatenate(residuos)
    ruido_rms = np.sqrt(np.mean(resid ** 2))   # LSB rms
    amp = np.median(amplitudes)                # LSB de pico

    # SINAD = potencia de la señal / potencia de ruido + distorsión
    sinad = 20 * np.log10((amp / np.sqrt(2)) / ruido_rms)
    enob = (sinad - 1.76) / 6.02
    # Referido a una senoide de fondo de escala (amplitud 512 LSB)
    sinad_fs = 20 * np.log10((N_CODES / 2 / np.sqrt(2)) / ruido_rms)
    enob_fs = (sinad_fs - 1.76) / 6.02

    r = dict(rafagas=len(residuos), ruido_rms=ruido_rms, amp=amp,
             sinad=sinad, enob=enob, sinad_fs=sinad_fs, enob_fs=enob_fs,
             q_rms=1 / np.sqrt(12))

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(11, 4.5))
    bins = np.arange(-5.25, 5.5, 0.5)
    ax1.hist(resid, bins=bins, edgecolor="k", alpha=0.8)
    ax1.set(xlabel="Residuo respecto a la senoide ajustada (LSB)",
            ylabel="Nº de muestras",
            title=f"Ruido: {ruido_rms:.2f} LSB rms ({len(residuos)} ráfagas, "
                  f"f ≤ {F_RUIDO_MAX} Hz)")
    pf = np.array(por_freq)
    ax2.semilogx(pf[:, 0], pf[:, 1], ".", ms=3, alpha=0.5)
    ax2.axvline(F_RUIDO_MAX, color="r", ls="--", lw=1,
                label=f"Límite usado ({F_RUIDO_MAX} Hz)")
    ax2.set(xlabel="Frecuencia de la senoide (Hz)",
            ylabel="Residuo rms por ráfaga (LSB)",
            title="El residuo crece con f (error de frecuencia del ajuste)")
    ax2.legend()
    guardar(fig, "05_ruido.png")
    return r


# ===========================================================================
# 4. ANCHO DE BANDA
# ===========================================================================
def analisis_ancho_banda(df):
    fig, ax = plt.subplots()
    cortes = []
    for nombre, g in df.groupby("fichero"):
        if g["freq_hz"].max() < 500e3:          # solo barridos completos
            continue
        # Amplitud pico a pico estimada por RMS: 2·sqrt(2)·desv. típica
        amp = g.groupby("freq_hz")["adc_code"].std() * 2 * np.sqrt(2)
        f = amp.index.to_numpy()
        ref = amp[f < 1e3].mean()               # referencia a baja frecuencia
        db = 20 * np.log10(amp.to_numpy() / ref)

        def corte(nivel):
            """Primera frecuencia donde cae por debajo de 'nivel' dB,
            interpolando en escala logarítmica."""
            i = np.argmax(db <= nivel)
            if db[i] > nivel:
                return np.nan
            return 10 ** np.interp(nivel, [db[i], db[i - 1]],
                                   [np.log10(f[i]), np.log10(f[i - 1])])

        cortes.append((nombre, f.max(), corte(-3), corte(-6)))
        ax.semilogx(f, db, ".-", ms=3, lw=0.8, label=nombre.replace("barrido_frecuencia_", ""))

    ax.axhline(-3, color="r", ls="--", lw=1, label="-3 dB")
    ax.axhline(-6, color="g", ls=":", lw=1, label="-6 dB (mitad)")
    ax.axvline(DATASHEET["bw"], color="gray", ls="-.", lw=1,
               label="Datasheet 38,5 kHz")
    ax.set(xlabel="Frecuencia (Hz)", ylabel="Amplitud relativa (dB)",
           title="Respuesta en frecuencia (senoide 2 Vpp, offset 2,5 V)",
           ylim=(-10, 1))
    ax.legend(fontsize=8)
    guardar(fig, "06_ancho_banda.png")

    f3 = np.array([c[2] for c in cortes])
    f6 = np.array([c[3] for c in cortes])
    return dict(cortes=cortes, f3=np.nanmean(f3), f6=np.nanmean(f6))


# ===========================================================================
# Resultados
# ===========================================================================
def main():
    df = cargar_barridos_frecuencia()
    dc = analisis_dc()
    hi = analisis_histograma(df)
    ru = analisis_ruido(df)
    bw = analisis_ancho_banda(df)

    filas = [
        ("Linealidad (R²)", f"{dc['r2']:.5f}", "-", "Barrido DC"),
        ("Vref real (desde la pendiente)", f"{dc['vref_real']:.3f} V", "5 V nominal", "Barrido DC"),
        ("Error de offset (transición 0→1)",
         f"{dc['offset_lsb']:+.1f} ± {dc['offset_lsb_err']:.1f} LSB "
         f"(T0→1 ≈ {dc['t01']*1e3:.0f} mV)", f"{DATASHEET['offset']:.0f} LSB", "Barrido DC"),
        ("Error de ganancia (pendiente, Vref = 5 V)",
         f"{dc['gain_pct']:+.2f} % ({dc['gain_lsb']:+.0f} LSB a fondo de escala)",
         f"{DATASHEET['gain']:.0f} LSB", "Barrido DC"),
        ("Error absoluto máx. (Vref = 5,00 V)", f"{dc['abs_nom']:.0f} LSB",
         f"{DATASHEET['abs']:.0f} LSB", "Barrido DC"),
        (f"Error absoluto máx. (Vref = {dc['vref_real']:.2f} V)", f"{dc['abs_real']:.0f} LSB",
         f"{DATASHEET['abs']:.0f} LSB", "Barrido DC"),
        ("DNL", f"{hi['dnl_min']:+.2f} / {hi['dnl_max']:+.2f} LSB",
         f"±{DATASHEET['dnl']} LSB", f"Histograma (códigos {hi['k_min']}-{hi['k_max']})"),
        ("INL", f"{hi['inl_min']:+.2f} / {hi['inl_max']:+.2f} LSB",
         f"±{DATASHEET['inl']} LSB", f"Histograma (códigos {hi['k_min']}-{hi['k_max']})"),
        ("Códigos perdidos", f"{hi['perdidos']}", "0 (no especifica)",
         f"Histograma (códigos {hi['k_min']}-{hi['k_max']})"),
        ("Ruido + distorsión", f"{ru['ruido_rms']:.2f} LSB rms",
         "-", f"Ajuste senoide ({ru['rafagas']} ráfagas)"),
        ("ENOB (senoide de 2 Vpp)", f"{ru['enob']:.1f} bits", "-", "Ajuste senoide"),
        ("ENOB (referido a fondo de escala)", f"{ru['enob_fs']:.1f} bits", "10 bits ideal",
         "Ajuste senoide"),
        ("Ancho de banda (-3 dB)", f"{bw['f3']/1e3:.0f} kHz",
         f"{DATASHEET['bw']/1e3:.1f} kHz", "Barrido en frecuencia"),
        ("Frecuencia a mitad de amplitud (-6 dB)", f"{bw['f6']/1e3:.0f} kHz", "-",
         "Barrido en frecuencia"),
    ]

    # --- Por pantalla ---------------------------------------------------
    print("\n" + "=" * 100)
    print(f"{'Parámetro':45s} {'Medido':38s} {'Datasheet':15s}")
    print("=" * 100)
    for p, med, ds, _ in filas:
        print(f"{p:45s} {med:38s} {ds:15s}")
    print("=" * 100)
    print(f"Barrido DC: {dc['n']} puntos, código máximo a 5 V = {dc['code_max']}, "
          f"dispersión respecto a la recta = {dc['resid_std']:.2f} LSB (σ)")
    print(f"Histograma: {hi['n']} muestras, mínimo {hi['min_hits']} muestras por código")
    print("Cortes por barrido:")
    for nombre, fmax, f3, f6 in bw["cortes"]:
        print(f"   {nombre}: hasta {fmax/1e3:.0f} kHz | -3 dB = {f3/1e3:.0f} kHz | "
              f"-6 dB = {f6/1e3 if not np.isnan(f6) else float('nan'):.0f} kHz")

    # --- A fichero markdown (para copiar al informe) --------------------
    with open(FIG / "resultados.md", "w", encoding="utf-8") as fh:
        fh.write("| Parámetro | Medido | Datasheet | Medida |\n|---|---|---|---|\n")
        for fila in filas:
            fh.write("| " + " | ".join(fila) + " |\n")
    print(f"\nFiguras y tabla guardadas en: {FIG}")


if __name__ == "__main__":
    main()
