#include <Arduino.h>

const uint8_t ADC_PIN = A0; // Canal 0 del ADC (A0)

// 500 muestras * 2 bytes = 1000 bytes (cabe holgadamente en los 2 KB de SRAM del ATmega328P)
const uint16_t BUFFER_SIZE = 500;
uint16_t adcBuffer[BUFFER_SIZE];

// Prescaler del ADC:
// 128 -> ~104 us/muestra (~9.6 kSPS)
// 32  -> ~26 us/muestra  (~38.5 kSPS, acorde al ancho de banda típico de 38.5 kHz del datasheet)
// 16  -> ~13 us/muestra  (~76.9 kSPS)
const uint8_t ADC_PRESCALER = 128;

static inline void setAdcPrescaler(uint8_t prescaler) {
  ADCSRA &= ~((1 << ADPS2) | (1 << ADPS1) | (1 << ADPS0));
  switch (prescaler) {
    case 16:  ADCSRA |= (1 << ADPS2); break;
    case 32:  ADCSRA |= (1 << ADPS2) | (1 << ADPS0); break;
    case 64:  ADCSRA |= (1 << ADPS2) | (1 << ADPS1); break;
    case 128:
    default:  ADCSRA |= (1 << ADPS2) | (1 << ADPS1) | (1 << ADPS0); break;
  }
}

void captureAndSendBurst() {
  uint32_t tStart = micros();

  for (uint16_t i = 0; i < BUFFER_SIZE; i++) {
    adcBuffer[i] = analogRead(ADC_PIN);
  }

  uint32_t elapsedUs = micros() - tStart;

  Serial.print(F("BURST "));
  Serial.print(BUFFER_SIZE);
  Serial.print(' ');
  Serial.println(elapsedUs);

  for (uint16_t i = 0; i < BUFFER_SIZE; i++) {
    Serial.println(adcBuffer[i]);
  }

  Serial.println(F("END"));
}

void setup() {
  Serial.begin(115200); // 115200 baudios
  while (!Serial) { ; }

  analogReference(DEFAULT); // Vref = Vcc (5 V)
  setAdcPrescaler(ADC_PRESCALER);

  // Lectura inicial de descarte (dummy read)
  (void)analogRead(ADC_PIN);
}

void loop() {
  if (Serial.available() > 0) {
    char cmd = (char)Serial.read();
    if (cmd == 'b' || cmd == 'B') {
      captureAndSendBurst();
    }
  }
}