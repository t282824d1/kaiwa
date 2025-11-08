#include <BLEDevice.h>
#include <BLEUtils.h>
#include <BLEServer.h>
#include <ESP32Servo.h>

#define SERVICE_UUID        "98CBE048-283E-4047-A06C-243895303213"
#define CHARACTERISTIC_UUID "95354988-08F7-4441-81B7-01D60E175C8D"

#define MOTOR_AIN1 25 
#define MOTOR_AIN2 26
#define MODE_PIN 5

#define SERVO_PIN 32
Servo myServo;

// グローバル変数としてCharacteristicを保持
BLECharacteristic *pCharacteristic;

int pwmState = 0;

bool moveRight = true;
bool servoTurnFlag = false;

unsigned long currentPwmChange = 0;
unsigned long currentServoMove = 0;
unsigned long currentServoReceive = 0;

class ServerCallbacks : public BLEServerCallbacks 
{
  // 接続時に呼び出される
  void onConnect(BLEServer* pServer) 
  {
    // 接続されたらAdvertisingを停止する
    BLEDevice::stopAdvertising();
    // servoTurnFlag = true;
  }

  // 切断された時に呼び出される
  void onDisconnect(BLEServer* pServer) 
  {
    // 再接続のためにもう一度Advertisingする
    BLEDevice::startAdvertising();
    servoTurnFlag = false;
    // ledcWrite(1, pwmState);
    // ledcWrite(0, 0);
  }
};

void setup() 
{
  Serial.begin(115200);

  myServo.attach(SERVO_PIN);
  // myServo.attach(SERVO_PIN, 1000, 2000);

  pinMode(MOTOR_AIN1, OUTPUT);
  pinMode(MOTOR_AIN2, OUTPUT);

  // pwmの初期設定
  ledcSetup (2, 490, 8); // 8ビットの分解能なので0~255で制御する
  ledcSetup (3, 490, 8);
  ledcAttachPin(MOTOR_AIN1, 2);
  ledcAttachPin(MOTOR_AIN2, 3);

  // モータードライバーのモード設定
  pinMode(MODE_PIN, OUTPUT);
  digitalWrite(MODE_PIN, HIGH);

  // myServo.write(180);
  // delay(1000);
  // myServo.write(0);

  Serial.println("Starting BLE work!");

  BLEDevice::init("BLETest");
  BLEServer *pServer = BLEDevice::createServer();

  pServer->setCallbacks(new ServerCallbacks());

  BLEService *pService = pServer->createService(SERVICE_UUID);
  pCharacteristic = pService->createCharacteristic(
                                         CHARACTERISTIC_UUID,
                                         BLECharacteristic::PROPERTY_READ |
                                         BLECharacteristic::PROPERTY_WRITE
                                       );


  pCharacteristic->setValue("firstValue");
  pService->start();

  // BLEAdvertising *pAdvertising = pServer->getAdvertising();  // this still is working for backward compatibility
  BLEAdvertising *pAdvertising = BLEDevice::getAdvertising();
  pAdvertising->addServiceUUID(SERVICE_UUID);
  pAdvertising->setScanResponse(true);
  pAdvertising->setMinPreferred(0x06);  // functions that help with iPhone connections issue
  pAdvertising->setMinPreferred(0x12);
  BLEDevice::startAdvertising();
  Serial.println("Characteristic defined! Now you can read it in your phone!");
}

void loop() 
{
  unsigned long now = millis();

  if(now - currentServoReceive >= 1000)
  {
    currentServoReceive = now;
    std::string servoState = pCharacteristic->getValue();
    // Serial.print("今のサーボフラグは");
    // Serial.println(servoState.c_str());
    if(servoState == "nowTalkButton")
    {
      servoTurnFlag = true;
      Serial.println("サーボフラグトゥルー");
    }
    if(servoState == "stopTalkButton")
    {
      servoTurnFlag = false;
      Serial.println("サーボフラグフォルス");

      ledcWrite(2, 0);
      ledcWrite(3, 0);
    }
  }

  if(now - currentPwmChange >= 2000)
  {
    // 現在の値を取得
    std::string currentValue = pCharacteristic->getValue();
    currentPwmChange = now;
    if(currentValue == "nowTalk")
    {
      Serial.println("回話開始！");
      if(pwmState >= 250) // 250
      {
        pwmState = 250; // 250
        // ピン0をpwmState、ピン1を0にしてモーターを回す
        ledcWrite(3, 0);
        ledcWrite(2, pwmState);
        Serial.println("maxSpeed!!");
        Serial.print("今のpwmの値は");
        Serial.print(pwmState);
        Serial.println("です");
        return;
      }
      pwmState += 10;
      Serial.print("今のpwmの値は");
      Serial.print(pwmState);
      Serial.println("です");
      // ピン0をpwmState、ピン1を0にしてモーターを回す
      ledcWrite(3, 0);
      ledcWrite(2, pwmState);
    }
    if((currentValue == "stopTalk") && (pwmState >= 10))
    {
      pwmState -= 10;
      Serial.print("今のpwmの値は");
      Serial.print(pwmState);
      Serial.println("です");
      // ピン0をpwmState、ピン1を0にしてモーターを回す
      ledcWrite(3, 0);
      ledcWrite(2, pwmState);
    }
  }

  if(now - currentServoMove >= 2000 && servoTurnFlag)
  {
    currentServoMove = now;
    if(moveRight)
    {
      myServo.write(180);
      Serial.println("180度に回します");
      moveRight = false;
    }else if(!moveRight)
    {
      myServo.write(0);
      Serial.println("0度に回します");
      moveRight = true;
    }
  }
}
