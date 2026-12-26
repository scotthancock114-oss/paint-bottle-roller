/*
  ===========================================================================
  Paint Bottle Roller v1  -  ESP32 firmware
  ===========================================================================
  What it does
    * ONE motor (spare Ender 3 NEMA17 + TMC2209), fixed in the base, does
      everything. It turns one vertical shaft behind the levels, and the shaft:
        - turns the crankshaft through a worm. Two cranks 180 deg apart drive
          the frames at the two ends of the stack, so the cap end rises
          while the drive end falls (+/-17 mm, about +/-10 deg), like a lab
          roller-rocker. Every level hangs on the same frames.
        - turns roller 4 of every level through a second worm at each level
          (up to 3 levels). Small gears link rollers 4, 3 and 2.
      The gearing is fixed: 7.5 roller turns per rock. At 20 rpm bottle
      speed that is one rock every 13.8 s.
    * It runs forward for RUN seconds, decelerates, pauses for PAUSE seconds,
      then runs in reverse, and repeats. The rock reverses too, which makes no
      difference to the bottles.
    * A SESSION lasts SESSION minutes (0 = run forever). After a session the
      motor keeps turning until the crankshaft is caps-up (home switch on the
      crank), then switches off. The worm holds the levels there. A new session starts every INTERVAL minutes
      (0 = only when you ask for one).
    * No display is needed. Join the Wi-Fi network "PaintRoller" and open
      http://192.168.4.1 to start, stop and change the settings (ENABLE_WIFI).
    * The ESP32 board's own BOOT button does the same by hand: short press =
      start, stop, or clear a fault; long press = BOOST (faster rolling for
      BOOST seconds). A button from GPIO4 to GND works the same way.
    * On-board LED: on = running, blinking = fault.
    * A display and knob are optional, see DISPLAY_TYPE.
    * Settings are stored in ESP32 flash (NVS) and survive power loss.
    * Optional jam detection using the TMC2209 StallGuard value. It needs the
      driver's UART wired (USE_TMC_UART). Calibrate it first - see the design
      doc's test checklist.

  Libraries (Arduino Library Manager or PlatformIO):
    * FastAccelStepper  (gin66)       - hardware step generation on ESP32
    * TMCStepper        (teemuatlut)  - only with USE_TMC_UART=1
    * U8g2              (olikraus)    - only with a display
  Board: "ESP32 Dev Module" (ESP32-WROOM-32 DevKitC, 38-pin).

  NOTE: this sketch has not been built with the real libraries or run on
  hardware yet (the logic was run in a desktop simulation). Expect to
  fix small things on first build; the structure and pin map are final.
  ===========================================================================
*/

#include <Arduino.h>
#include <Preferences.h>

// Display: 0 = none (default), 1 = stock Ender 3 12864 display and its knob on the
// EXP1 ribbon (ST7920 over SPI, through a 74HCT125 buffer), 2 = SSD1306 OLED + KY-040.
#ifndef DISPLAY_TYPE
#define DISPLAY_TYPE 0
#endif

// TMC2209 UART: 0 = not wired (default). Tie MS1 and MS2 to VIO for 16 microsteps and
// set the current with the module's trim pot. 1 = wired: the firmware sets the current
// and can detect jams. Tie MS1 and MS2 to GND.
#ifndef USE_TMC_UART
#define USE_TMC_UART 0
#endif

#include <FastAccelStepper.h>
#if USE_TMC_UART
#include <TMCStepper.h>
#endif
#if DISPLAY_TYPE
#include <Wire.h>
#include <U8g2lib.h>
#include "driver/gpio.h"
#endif

#ifndef ENABLE_WIFI
#define ENABLE_WIFI 1          // set to 0 to build without the web page
#endif
#if ENABLE_WIFI
#include <WiFi.h>
#include <WebServer.h>
const char* AP_SSID = "PaintRoller";
const char* AP_PASS = "changeme123";   // >= 8 chars. CHANGE THIS.
#endif

// ---------------------------------------------------------------------------
// Pin map (ESP32 DevKitC). Avoid strapping pins 0, 2(LED ok), 5, 12, 15.
// ---------------------------------------------------------------------------
constexpr uint8_t PIN_MOTOR_STEP = 25;
constexpr uint8_t PIN_MOTOR_DIR  = 26;
constexpr uint8_t PIN_MOTOR_EN   = 27;   // TMC2209 EN is active LOW
constexpr uint8_t PIN_TMC_RX    = 16;   // Serial2 RX  <- PDN_UART
constexpr uint8_t PIN_TMC_TX    = 17;   // Serial2 TX  -> 1k resistor -> PDN_UART
#if DISPLAY_TYPE == 1
// Ender 3 display EXP1 ribbon (Marlin CR10_STOCKDISPLAY pin names):
//   EXP1-1 BEEPER, 2 BTN_ENC, 3 BTN_EN1, 5 BTN_EN2, 6 LCD_D4 (SCK),
//   7 LCD_RS (CS), 8 LCD_EN (MOSI), 9 GND, 10 5V.
// SCK, MOSI, CS and the beeper go through a 74HCT125 powered from 5 V.
constexpr uint8_t PIN_LCD_SCK   = 18;   // VSPI SCK  -> HCT125 -> EXP1-6
constexpr uint8_t PIN_LCD_MOSI  = 23;   // VSPI MOSI -> HCT125 -> EXP1-8
constexpr uint8_t PIN_LCD_CS    = 5;    //           -> HCT125 -> EXP1-7 (ST7920 CS is active high; GPIO5 is a strapping pin, but the HCT125 input does not load it at boot)
constexpr uint8_t PIN_BEEPER    = 14;   //           -> HCT125 -> EXP1-1
constexpr uint8_t PIN_ENC_A     = 19;   // EXP1-3 BTN_EN1
constexpr uint8_t PIN_ENC_B     = 21;   // EXP1-5 BTN_EN2
constexpr uint8_t PIN_ENC_SW    = 22;   // EXP1-2 BTN_ENC (knob click)
#elif DISPLAY_TYPE == 2
constexpr uint8_t PIN_SDA       = 21;   // OLED
constexpr uint8_t PIN_SCL       = 22;
constexpr uint8_t PIN_ENC_A     = 18;   // KY-040 CLK
constexpr uint8_t PIN_ENC_B     = 19;   // KY-040 DT
constexpr uint8_t PIN_ENC_SW    = 23;   // KY-040 SW
#endif
constexpr uint8_t PIN_BOOT_BTN  = 0;    // the board's own BOOT button
constexpr uint8_t PIN_MIX_BTN   = 4;    // optional extra button to GND, same job
constexpr uint8_t PIN_HOME_SW   = 32;   // endstop to GND, internal pull-up
constexpr uint8_t PIN_LED       = 2;    // on-board LED: on = running, blinking = fault

// ---------------------------------------------------------------------------
// Mechanics - change these if you change the hardware
// ---------------------------------------------------------------------------
constexpr float    BOTTLE_DIA_MM     = 26.0f;  // measured bottle body diameter
constexpr float    ROLLER_DIA_MM     = 16.0f;  // roller OD over the O-rings
constexpr float    MOTOR_PER_ROLLER  = (35.0f / 33.0f) * (12.0f / 3.0f); // motor 33T:35T shaft, 3-start worm:12T roller gear = 4.242
constexpr float    ROLLER_PER_ROCK   = 30.0f * 3.0f / 12.0f;  // one-start worm on the same shaft, 30T crank wheel = 7.5
constexpr uint16_t MICROSTEPS        = 16;     // TMC2209 interpolates to 256 anyway
constexpr uint32_t STEPS_PER_REV     = 200UL * MICROSTEPS;
constexpr bool     DIR_INVERT        = false;  // flip if "FWD" turns the wrong way

// Home switch on the crankshaft: a flag presses it where the cap end is at its
// highest point (crank top dead centre), so the stack parks caps-up.
// A stock Ender 3 endstop wired S + GND is normally-closed: pressed reads HIGH.
constexpr bool     HAS_HOME_SWITCH   = true;
constexpr int      HOME_TRIGGERED_LEVEL = HIGH;  // check in the test checklist

// TMC2209 (BigTreeTech v1.3 style modules use 0.11 ohm sense resistors)
constexpr float    R_SENSE           = 0.11f;
constexpr uint8_t  ADDR_MOTOR        = 0b00;   // MS1=GND MS2=GND

constexpr uint32_t MOTOR_ACCEL       = 4000;   // steps/s^2, about 2 s to full speed
constexpr int      PARK_RPM          = 10;     // bottle speed while looking for the home switch (one rock = 28 s)
constexpr uint32_t HOME_TIMEOUT_MS   = 60000;  // give up parking after this (> one rock at PARK_RPM)

// ---------------------------------------------------------------------------
// Settings (persisted). All int16 so the menu and web page can share code.
// ---------------------------------------------------------------------------
constexpr uint32_t SETTINGS_MAGIC = 0x50525632;  // "PRV2" - bump if struct changes

struct Settings {
  uint32_t magic;
  int16_t bottleRpm;      // bottle speed in normal sessions
  int16_t runSec;         // run time per direction
  int16_t pauseSec;       // pause between directions
  int16_t sessionMin;     // session length, 0 = continuous
  int16_t intervalMin;    // start a session every N minutes, 0 = manual only
  int16_t boostRpm;       // bottle speed in boost
  int16_t boostSec;       // boost length
  int16_t motormA;        // TMC2209 RMS current
  int16_t stallOn;        // 1 = jam detection active
  int16_t stallThresh;    // SG_RESULT below this for 0.5 s = jam
};

Settings cfg;

void setDefaults() {
  cfg.magic         = SETTINGS_MAGIC;
  cfg.bottleRpm     = 20;
  cfg.runSec        = 120;
  cfg.pauseSec      = 5;
  cfg.sessionMin    = 10;
  cfg.intervalMin   = 360;   // every 6 h
  cfg.boostRpm      = 40;
  cfg.boostSec      = 120;
  cfg.motormA       = 800;   // Ender 3 NEMA17 drives up to 3 levels
  cfg.stallOn       = 0;
  cfg.stallThresh   = 20;
}

Preferences prefs;

void loadSettings() {
  prefs.begin("roller", false);
  size_t n = prefs.getBytes("cfg", &cfg, sizeof(cfg));
  if (n != sizeof(cfg) || cfg.magic != SETTINGS_MAGIC) {
    setDefaults();
    prefs.putBytes("cfg", &cfg, sizeof(cfg));
  }
}

void saveSettings() {
  // NVS does wear-levelling; we only write when a value actually changed.
  prefs.putBytes("cfg", &cfg, sizeof(cfg));
}

// ---------------------------------------------------------------------------
// Menu definition: one table drives the OLED menu and the web page.
// ---------------------------------------------------------------------------
enum class Action : uint8_t { None, MixNow, Boost, Stop, Defaults, Back };

struct MenuItem {
  const char* label;
  const char* key;      // web form field name
  int16_t*    val;      // nullptr for actions
  int16_t     mn, mx, step;
  const char* unit;
  Action      action;
};

MenuItem menu[] = {
  {"Bottle speed",  "rpm",   &cfg.bottleRpm,     5,   40,  1, "rpm", Action::None},
  {"Run/direction", "run",   &cfg.runSec,       10, 1800, 10, "s",   Action::None},
  {"Pause",         "pause", &cfg.pauseSec,      0,   60,  1, "s",   Action::None},
  {"Session",       "sess",  &cfg.sessionMin,    0,  240,  1, "min", Action::None},
  {"Every",         "every", &cfg.intervalMin,   0, 1440, 15, "min", Action::None},
  {"Boost speed",   "brpm",  &cfg.boostRpm,     10,   60,  1, "rpm", Action::None},
  {"Boost time",    "bsec",  &cfg.boostSec,     30,  600, 10, "s",   Action::None},
#if USE_TMC_UART
  {"Motor current", "ma",    &cfg.motormA,     300, 1200, 50, "mA",  Action::None},
  {"Jam detect",    "jam",   &cfg.stallOn,       0,    1,  1, "",    Action::None},
  {"Jam threshold", "jamt",  &cfg.stallThresh,   0,  255,  1, "",    Action::None},
#endif
  {"> Mix now",     nullptr, nullptr, 0, 0, 0, "", Action::MixNow},
  {"> Boost",       nullptr, nullptr, 0, 0, 0, "", Action::Boost},
  {"> Stop",        nullptr, nullptr, 0, 0, 0, "", Action::Stop},
  {"> Defaults",    nullptr, nullptr, 0, 0, 0, "", Action::Defaults},
  {"< Back",        nullptr, nullptr, 0, 0, 0, "", Action::Back},
};
constexpr int MENU_LEN = sizeof(menu) / sizeof(menu[0]);

// ---------------------------------------------------------------------------
// Hardware objects
// ---------------------------------------------------------------------------
#if DISPLAY_TYPE == 1
U8G2_ST7920_128X64_F_HW_SPI oled(U8G2_R0, PIN_LCD_CS, U8X8_PIN_NONE);   // VSPI: SCK 18, MOSI 23

// Short beep on the Ender 3 display's buzzer (driven like Marlin does, with a tone).
void beep(uint16_t ms = 15, uint16_t hz = 2500) { tone(PIN_BEEPER, hz, ms); }
#elif DISPLAY_TYPE == 2
U8G2_SSD1306_128X64_NONAME_F_HW_I2C oled(U8G2_R0, U8X8_PIN_NONE);
#endif
#if DISPLAY_TYPE != 1
void beep(uint16_t = 15, uint16_t = 2500) {}
#endif
FastAccelStepperEngine engine;
FastAccelStepper* motor = nullptr;
#if USE_TMC_UART
TMC2209Stepper drv(&Serial2, R_SENSE, ADDR_MOTOR);
#endif
bool drvOk = false;         // true once the driver answers on its UART

// ---------------------------------------------------------------------------
// State machine
// ---------------------------------------------------------------------------
enum class Mode  : uint8_t { Idle, Session, Boost, Parking, Fault };
enum class Phase : uint8_t { RunFwd, StopA, PauseA, RunRev, StopB, PauseB };

Mode     mode = Mode::Idle;
Phase    phase = Phase::RunFwd;
uint32_t modeStart = 0;     // when the current session/boost started
uint32_t phaseStart = 0;    // when the current phase started
uint32_t idleStart = 0;     // when we last became idle (interval timer)
const char* faultMsg = "";
int      lastSG = -1;       // last StallGuard reading, shown on screen
uint8_t  stallCount = 0;
enum class Park : uint8_t { Slowing, Seeking, Stopping };
Park     park = Park::Slowing;  // step of the parking move

// Convert a bottle RPM to a motor step rate.
uint32_t motorHz(int bottleRpm) {
  float rollerRpm = bottleRpm * BOTTLE_DIA_MM / ROLLER_DIA_MM;  // bottle turns slower
  return (uint32_t)(rollerRpm * MOTOR_PER_ROLLER * STEPS_PER_REV / 60.0f);
}

// Seconds for one full rock (cap end up, down, back up) at a bottle RPM.
float rockSeconds(int bottleRpm) {
  return 60.0f * ROLLER_PER_ROCK / (bottleRpm * BOTTLE_DIA_MM / ROLLER_DIA_MM);
}

bool homeTriggered() {
  return digitalRead(PIN_HOME_SW) == HOME_TRIGGERED_LEVEL;
}

void applyCurrent() {
#if USE_TMC_UART
  if (drvOk) drv.rms_current(cfg.motormA);
#endif
}

void motorOn()  { motor->enableOutputs();  digitalWrite(PIN_LED, HIGH); }
void motorOff() { motor->disableOutputs(); digitalWrite(PIN_LED, LOW); }

int activeRpm() { return mode == Mode::Boost ? cfg.boostRpm : cfg.bottleRpm; }

void enterPhase(Phase p) {
  phase = p;
  phaseStart = millis();
  stallCount = 0;
  switch (p) {
    case Phase::RunFwd: motor->setSpeedInHz(motorHz(activeRpm())); motor->runForward();  break;
    case Phase::RunRev: motor->setSpeedInHz(motorHz(activeRpm())); motor->runBackward(); break;
    case Phase::StopA:
    case Phase::StopB:  motor->stopMove(); break;   // decelerates, no jerk
    default: break;                                 // pauses: nothing to do
  }
}

void startRun(bool boost) {
  if (mode == Mode::Fault) return;
  mode = boost ? Mode::Boost : Mode::Session;
  modeStart = millis();
  motorOn();
  enterPhase(Phase::RunFwd);
}

// Graceful end: stop, then turn slowly on to caps-up, then power down.
void endRun() {
  motor->stopMove();
  mode = Mode::Parking;
  modeStart = millis();
  park = Park::Slowing;
}

void fault(const char* msg) {
  motor->forceStop();
  motorOff();               // the worm holds the levels where they are
  faultMsg = msg;
  mode = Mode::Fault;
}

void finishParking() {
  motorOff();
  mode = Mode::Idle;
  idleStart = millis();
}

void updateParking() {
  switch (park) {
    case Park::Slowing:                           // let the session's motion ramp down
      if (motor->isRunning()) return;
      if (!HAS_HOME_SWITCH || homeTriggered()) { finishParking(); return; }
      motorOn();
      motor->setSpeedInHz(motorHz(PARK_RPM));
      motor->runForward();
      modeStart = millis();
      park = Park::Seeking;
      break;
    case Park::Seeking:
      if (homeTriggered()) { motor->stopMove(); park = Park::Stopping; }   // runs on about 7 deg of crank
      else if (millis() - modeStart > HOME_TIMEOUT_MS) fault("Home switch?");
      break;
    case Park::Stopping:
      if (!motor->isRunning()) finishParking();
      break;
  }
}

#if USE_TMC_UART
// Jam detection: StallGuard falls toward 0 as load rises. Only checked while
// cruising (not accelerating) in a run phase. The one motor also carries the
// rocking, so the reading rises and falls once per rock: calibrate over a full one.
void checkStall() {
  static uint32_t lastCheck = 0;
  uint32_t now = millis();
  if (now - lastCheck < 100) return;
  lastCheck = now;
  if (!drvOk) return;
  lastSG = drv.SG_RESULT();
  bool cruising = (phase == Phase::RunFwd || phase == Phase::RunRev) &&
                  (now - phaseStart > 3000);
  if (!cfg.stallOn || !cruising) { stallCount = 0; return; }
  if (lastSG < cfg.stallThresh) {
    if (++stallCount >= 5) fault("Drive jam");
  } else {
    stallCount = 0;
  }
}
#else
void checkStall() {}
#endif

void updateMotion() {
  uint32_t now = millis();
  switch (mode) {
    case Mode::Idle:
      if (cfg.intervalMin > 0 && now - idleStart >= (uint32_t)cfg.intervalMin * 60000UL)
        startRun(false);
      break;

    case Mode::Session:
    case Mode::Boost: {
      uint32_t limit = (mode == Mode::Boost) ? (uint32_t)cfg.boostSec * 1000UL
                                             : (uint32_t)cfg.sessionMin * 60000UL;
      if (limit > 0 && now - modeStart >= limit) { endRun(); break; }
      uint32_t inPhase = now - phaseStart;
      switch (phase) {
        case Phase::RunFwd: if (inPhase >= (uint32_t)cfg.runSec * 1000UL) enterPhase(Phase::StopA); break;
        case Phase::StopA:  if (!motor->isRunning()) enterPhase(Phase::PauseA); break;
        case Phase::PauseA: if (inPhase >= (uint32_t)cfg.pauseSec * 1000UL) enterPhase(Phase::RunRev); break;
        case Phase::RunRev: if (inPhase >= (uint32_t)cfg.runSec * 1000UL) enterPhase(Phase::StopB); break;
        case Phase::StopB:  if (!motor->isRunning()) enterPhase(Phase::PauseB); break;
        case Phase::PauseB: if (inPhase >= (uint32_t)cfg.pauseSec * 1000UL) enterPhase(Phase::RunFwd); break;
      }
      checkStall();
      break;
    }

    case Mode::Parking: updateParking(); break;
    case Mode::Fault:   break;
  }
}

// Called after a setting changed so a running session follows it at once.
void applyLiveChanges() {
  applyCurrent();
  if (mode == Mode::Session || mode == Mode::Boost) {
    if (phase == Phase::RunFwd || phase == Phase::RunRev) {
      motor->setSpeedInHz(motorHz(activeRpm()));
      motor->applySpeedAcceleration();
    }
  }
}

// ---------------------------------------------------------------------------
// Inputs: rotary encoder (interrupt driven) and two buttons
// ---------------------------------------------------------------------------
#if DISPLAY_TYPE
volatile int16_t encRaw = 0;
volatile uint8_t encState = 0;

void IRAM_ATTR encISR() {
  // Quadrature lookup: index = previous AB << 2 | current AB
  static const int8_t table[16] = {0,-1,1,0, 1,0,0,-1, -1,0,0,1, 0,1,-1,0};
  uint8_t ab = (gpio_get_level((gpio_num_t)PIN_ENC_A) << 1) | gpio_get_level((gpio_num_t)PIN_ENC_B);
  encState = ((encState << 2) | ab) & 0x0F;
  encRaw += table[encState];
}

// Returns whole detents turned since last call (KY-040 = 4 edges per detent).
int readEncoder() {
  noInterrupts();
  int16_t raw = encRaw;
  int detents = raw / 4;
  encRaw = raw - detents * 4;
  interrupts();
  return detents;
}
#endif

enum class BtnEvent : uint8_t { None, Short, Long };

struct Button {
  uint8_t  pin;
  bool     down = false;
  bool     longFired = false;
  uint32_t changedAt = 0;
  uint32_t downAt = 0;

  explicit Button(uint8_t p) : pin(p) {}

  BtnEvent update() {
    bool level = digitalRead(pin) == LOW;           // pressed = LOW
    uint32_t now = millis();
    if (level != down && now - changedAt > 25) {    // 25 ms debounce
      changedAt = now;
      down = level;
      if (down) { downAt = now; longFired = false; }
      else if (!longFired) return BtnEvent::Short;
    }
    if (down && !longFired && now - downAt > 800) {
      longFired = true;
      return BtnEvent::Long;
    }
    return BtnEvent::None;
  }
};

#if DISPLAY_TYPE
Button encBtn(PIN_ENC_SW);
#endif
Button mixBtn(PIN_MIX_BTN);
Button bootBtn(PIN_BOOT_BTN);

// ---------------------------------------------------------------------------
// User interface
// ---------------------------------------------------------------------------
enum class Ui : uint8_t { Status, Menu, Edit };
Ui  ui = Ui::Status;
int menuIdx = 0;
int menuTop = 0;
bool editDirty = false;
uint32_t lastInputAt = 0;

void runAction(Action a) {
  switch (a) {
    case Action::MixNow:   if (mode == Mode::Idle) startRun(false); ui = Ui::Status; break;
    case Action::Boost:    if (mode == Mode::Idle || mode == Mode::Session) {
                             if (mode == Mode::Session) { mode = Mode::Boost; modeStart = millis(); applyLiveChanges(); }
                             else startRun(true);
                           }
                           ui = Ui::Status; break;
    case Action::Stop:     if (mode == Mode::Session || mode == Mode::Boost) endRun();
                           else if (mode == Mode::Fault) { mode = Mode::Idle; idleStart = millis(); }
                           ui = Ui::Status; break;
    case Action::Defaults: setDefaults(); saveSettings(); applyLiveChanges(); break;
    case Action::Back:     ui = Ui::Status; break;
    default: break;
  }
}

// MIX or BOOT, short press: start when idle, stop when running, clear a fault.
// Long press: boost.
void buttonPress(BtnEvent e) {
  if (e == BtnEvent::Short) runAction(mode == Mode::Idle ? Action::MixNow : Action::Stop);
  if (e == BtnEvent::Long)  runAction(Action::Boost);
}

#if !DISPLAY_TYPE
void handleInputs() {
  buttonPress(mixBtn.update());
  buttonPress(bootBtn.update());
}
#else
void handleInputs() {
  int turn = readEncoder();
  BtnEvent eb = encBtn.update();
  BtnEvent mb = mixBtn.update();
  BtnEvent bb = bootBtn.update();
  if (mb == BtnEvent::None) mb = bb;
  if (turn || eb != BtnEvent::None || mb != BtnEvent::None) lastInputAt = millis();
  if (eb != BtnEvent::None || mb != BtnEvent::None) beep();

  // MIX button works from any screen
  buttonPress(mb);

  switch (ui) {
    case Ui::Status:
      if (eb == BtnEvent::Short) {
        if (mode == Mode::Fault) runAction(Action::Stop);      // clear fault
        else { ui = Ui::Menu; menuIdx = 0; menuTop = 0; }
      }
      if (eb == BtnEvent::Long) {
        if (mode == Mode::Idle) startRun(false);
        else runAction(Action::Stop);
      }
      break;

    case Ui::Menu:
      if (turn) {
        menuIdx = constrain(menuIdx + turn, 0, MENU_LEN - 1);
        if (menuIdx < menuTop) menuTop = menuIdx;
        if (menuIdx > menuTop + 4) menuTop = menuIdx - 4;
      }
      if (eb == BtnEvent::Short) {
        if (menu[menuIdx].val) { ui = Ui::Edit; editDirty = false; }
        else runAction(menu[menuIdx].action);
      }
      if (eb == BtnEvent::Long) ui = Ui::Status;
      break;

    case Ui::Edit: {
      MenuItem& m = menu[menuIdx];
      if (turn) {
        int v = constrain(*m.val + turn * m.step, m.mn, m.mx);
        if (v != *m.val) { *m.val = v; editDirty = true; applyLiveChanges(); }
      }
      if (eb != BtnEvent::None) {
        if (editDirty) saveSettings();
        ui = Ui::Menu;
      }
      break;
    }
  }

  // Drop back to the status screen after 30 s without input
  if (ui != Ui::Status && millis() - lastInputAt > 30000) {
    if (ui == Ui::Edit && editDirty) saveSettings();
    ui = Ui::Status;
  }
}
#endif

const char* modeName() {
  switch (mode) {
    case Mode::Idle:    return "IDLE";
    case Mode::Session: return "MIXING";
    case Mode::Boost:   return "BOOST";
    case Mode::Parking: return "PARKING";
    case Mode::Fault:   return "FAULT";
  }
  return "?";
}

#if DISPLAY_TYPE
const char* phaseName() {
  switch (phase) {
    case Phase::RunFwd: return "Forward";
    case Phase::RunRev: return "Reverse";
    case Phase::StopA: case Phase::StopB: return "Slowing";
    default: return "Pause";
  }
}

// mm:ss or h:mm text for a duration in ms
void fmtDur(char* out, size_t n, uint32_t ms) {
  uint32_t s = ms / 1000;
  if (s >= 3600) snprintf(out, n, "%luh%02lum", (unsigned long)(s / 3600), (unsigned long)((s % 3600) / 60));
  else           snprintf(out, n, "%lu:%02lu", (unsigned long)(s / 60), (unsigned long)(s % 60));
}

void drawStatus() {
  char line[32], t[12];
  uint32_t now = millis();
  oled.setFont(u8g2_font_7x13B_tf);
  oled.drawStr(0, 12, modeName());
  oled.setFont(u8g2_font_6x10_tf);
  snprintf(line, sizeof line, "%drpm rock %ds", activeRpm(), (int)(rockSeconds(activeRpm()) + 0.5f));
  oled.drawStr(128 - oled.getStrWidth(line), 12, line);

  if (mode == Mode::Session || mode == Mode::Boost) {
    uint32_t phaseLen = (phase == Phase::RunFwd || phase == Phase::RunRev) ? cfg.runSec * 1000UL
                      : (phase == Phase::PauseA || phase == Phase::PauseB) ? cfg.pauseSec * 1000UL : 0;
    uint32_t inPhase = now - phaseStart;
    fmtDur(t, sizeof t, phaseLen > inPhase ? phaseLen - inPhase : 0);
    snprintf(line, sizeof line, "%-8s %s", phaseName(), t);
    oled.drawStr(0, 28, line);
    uint32_t limit = (mode == Mode::Boost) ? cfg.boostSec * 1000UL : cfg.sessionMin * 60000UL;
    if (limit == 0) snprintf(line, sizeof line, "Continuous");
    else { fmtDur(t, sizeof t, limit > now - modeStart ? limit - (now - modeStart) : 0);
           snprintf(line, sizeof line, "Ends in  %s", t); }
    oled.drawStr(0, 40, line);
  } else if (mode == Mode::Idle) {
    if (cfg.intervalMin == 0) snprintf(line, sizeof line, "Manual only");
    else { uint32_t iv = cfg.intervalMin * 60000UL, el = now - idleStart;
           fmtDur(t, sizeof t, iv > el ? iv - el : 0);
           snprintf(line, sizeof line, "Next in  %s", t); }
    oled.drawStr(0, 28, line);
  } else if (mode == Mode::Fault) {
    oled.drawStr(0, 28, faultMsg);
    oled.drawStr(0, 40, "Click to clear");
  } else {
    oled.drawStr(0, 28, "Parking caps up...");
  }

  snprintf(line, sizeof line, "SG:%d %s", lastSG, drvOk || !USE_TMC_UART ? "" : "DRIVER?");
  oled.drawStr(0, 52, line);
  oled.drawStr(0, 63, "Click=menu Hold=go/stop");
}

void drawMenu() {
  oled.setFont(u8g2_font_6x10_tf);
  for (int row = 0; row < 5 && menuTop + row < MENU_LEN; row++) {
    int i = menuTop + row;
    int y = 11 + row * 12;
    bool sel = (i == menuIdx);
    if (sel) { oled.drawBox(0, y - 9, 128, 11); oled.setDrawColor(0); }
    oled.drawStr(2, y, menu[i].label);
    if (menu[i].val) {
      char v[16];
      if (menu[i].mx == 1) snprintf(v, sizeof v, "%s", *menu[i].val ? "On" : "Off");
      else snprintf(v, sizeof v, "%d%s", *menu[i].val, menu[i].unit);
      int x = 126 - oled.getStrWidth(v);
      if (sel && ui == Ui::Edit) oled.drawStr(x - 8, y, ">");
      oled.drawStr(x, y, v);
    }
    oled.setDrawColor(1);
  }
}

void drawScreen() {
  static uint32_t last = 0;
  if (millis() - last < 200) return;     // 5 fps is plenty and keeps I2C quiet
  last = millis();
  oled.clearBuffer();
  if (ui == Ui::Status) drawStatus(); else drawMenu();
  oled.sendBuffer();
}
#else
void drawScreen() {}
#endif

// ---------------------------------------------------------------------------
// Optional Wi-Fi page: join "PaintRoller" and browse to http://192.168.4.1
// ---------------------------------------------------------------------------
#if ENABLE_WIFI
WebServer server(80);

void handleRoot() {
  String h = F("<!doctype html><html><head><meta name=viewport content='width=device-width'>"
               "<title>Paint Roller</title><style>body{font-family:sans-serif;max-width:420px;margin:auto;padding:12px}"
               "label{display:flex;justify-content:space-between;margin:6px 0}input{width:90px}"
               "a.b{display:inline-block;padding:8px 14px;margin:4px;background:#333;color:#fff;border-radius:6px;text-decoration:none}"
               "</style></head><body><h2>Paint Roller</h2>");
  h += "<p>Status: <b>"; h += modeName();
  if (mode == Mode::Fault) { h += ": "; h += faultMsg; h += " (press Stop to clear)"; }
  h += "</b></p>";
  h += F("<p><a class=b href='/mix'>Mix now</a><a class=b href='/boost'>Boost</a><a class=b href='/stop'>Stop</a></p>"
         "<form action='/set'>");
  for (int i = 0; i < MENU_LEN; i++) {
    if (!menu[i].val) continue;
    h += "<label>"; h += menu[i].label; h += " ("; h += menu[i].unit; h += ")";
    h += "<input type=number name='"; h += menu[i].key;
    h += "' min="; h += menu[i].mn; h += " max="; h += menu[i].mx;
    h += " value="; h += *menu[i].val; h += "></label>";
  }
  h += F("<p><button>Save</button></p></form></body></html>");
  server.send(200, "text/html", h);
}

void redirectHome() { server.sendHeader("Location", "/"); server.send(303); }

void handleSet() {
  bool changed = false;
  for (int i = 0; i < MENU_LEN; i++) {
    if (!menu[i].val || !server.hasArg(menu[i].key)) continue;
    int v = constrain(server.arg(menu[i].key).toInt(), menu[i].mn, menu[i].mx);
    if (v != *menu[i].val) { *menu[i].val = v; changed = true; }
  }
  if (changed) { saveSettings(); applyLiveChanges(); }
  redirectHome();
}

void setupWifi() {
  WiFi.mode(WIFI_AP);
  WiFi.softAP(AP_SSID, AP_PASS);
  server.on("/", handleRoot);
  server.on("/set", handleSet);
  server.on("/mix",   [] { runAction(Action::MixNow); redirectHome(); });
  server.on("/boost", [] { runAction(Action::Boost);  redirectHome(); });
  server.on("/stop",  [] { runAction(Action::Stop);   redirectHome(); });
  server.begin();
}
#endif

// ---------------------------------------------------------------------------
// Setup and loop
// ---------------------------------------------------------------------------
#if USE_TMC_UART
bool initDriver(TMC2209Stepper& d, uint16_t mA) {
  d.begin();
  d.pdn_disable(true);        // PDN_UART pin is used for UART, not power-down
  d.mstep_reg_select(true);   // microsteps from register, not MS pins (those set the address)
  d.I_scale_analog(false);    // current from register
  d.toff(4);
  d.blank_time(24);
  d.rms_current(mA);
  d.microsteps(MICROSTEPS);
  d.intpol(true);             // interpolate to 256 microsteps: smoother, quieter
  d.en_spreadCycle(false);    // StealthChop = near silent
  d.pwm_autoscale(true);
  d.pwm_autograd(true);
  d.TCOOLTHRS(0xFFFFF);       // allow StallGuard readings at low speed
  d.SGTHRS(0);                // we poll SG_RESULT instead of using DIAG
  return d.test_connection() == 0;
}
#endif

void setup() {
  Serial.begin(115200);
  pinMode(PIN_LED, OUTPUT);
  pinMode(PIN_MIX_BTN, INPUT_PULLUP);
  pinMode(PIN_BOOT_BTN, INPUT_PULLUP);
  pinMode(PIN_HOME_SW, INPUT_PULLUP);
#if DISPLAY_TYPE
  pinMode(PIN_ENC_A, INPUT_PULLUP);
  pinMode(PIN_ENC_B, INPUT_PULLUP);
  pinMode(PIN_ENC_SW, INPUT_PULLUP);
  attachInterrupt(digitalPinToInterrupt(PIN_ENC_A), encISR, CHANGE);
  attachInterrupt(digitalPinToInterrupt(PIN_ENC_B), encISR, CHANGE);
#endif

  loadSettings();

#if DISPLAY_TYPE == 1
  pinMode(PIN_BEEPER, OUTPUT);
  oled.setBusClock(600000);                 // the ST7920 is slow; 600 kHz is safe through the buffer
#elif DISPLAY_TYPE == 2
  Wire.begin(PIN_SDA, PIN_SCL);
#endif
#if DISPLAY_TYPE
  oled.begin();
  oled.clearBuffer();
  oled.setFont(u8g2_font_6x10_tf);
  oled.drawStr(0, 20, "Paint Roller v1");
  oled.drawStr(0, 36, "Starting...");
  oled.sendBuffer();
#endif

#if USE_TMC_UART
  Serial2.begin(115200, SERIAL_8N1, PIN_TMC_RX, PIN_TMC_TX);
  drvOk = initDriver(drv, cfg.motormA);
  Serial.printf("TMC2209 %s\n", drvOk ? "OK" : "NOT FOUND");
#endif

  engine.init();
  motor = engine.stepperConnectToPin(PIN_MOTOR_STEP);
  if (!motor) { Serial.println("Stepper init failed"); while (true) delay(1000); }
  motor->setDirectionPin(PIN_MOTOR_DIR, !DIR_INVERT);
  motor->setEnablePin(PIN_MOTOR_EN, true);  // true = EN is active LOW
  motor->setAutoEnable(false);
  motor->setAcceleration(MOTOR_ACCEL);
  motorOff();

#if ENABLE_WIFI
  setupWifi();
#endif

  // Park caps-up on power-up, then wait for the first interval.
  mode = Mode::Parking;
  modeStart = millis();
  idleStart = millis();
  lastInputAt = millis();
}

void loop() {
  handleInputs();
  updateMotion();
  drawScreen();
  if (mode == Mode::Fault) digitalWrite(PIN_LED, millis() / 250 % 2);   // blink
#if ENABLE_WIFI
  server.handleClient();
#endif
}
