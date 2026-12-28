# Lab 1 - Caracterización del ADC del ATmega328P

| Carpeta | Contenido |
|---|---|
| `arduino_bw/` | Programa del Arduino: envía ráfagas de 500 muestras |
| `tests/adc_test.py` | Barrido DC de 0 a 5 V en pasos de 10 mV |
| `tests/bandwith_test.py` | Senoide de 2 Vpp, barrido en frecuencia |
| `analisis/caracterizacion_adc.py` | Calcula todos los parámetros y genera las figuras |
| `outputs/` | Medidas (CSV) |
| `outputs/informe/` | Figuras y tabla de resultados |

Para repetir el análisis (no hace falta el montaje):

    pip install numpy pandas matplotlib
    python analisis/caracterizacion_adc.py
