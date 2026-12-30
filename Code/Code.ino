#include <ESP32Servo.h>

Servo myServo;

const int servoPin = 18;
const int trigPin = 32;
const int echoPin = 33;

const float speedOfSound = 0.0343;
const int maxDistance = 200;

const int minAngle = 0;
const int maxAngle = 180;
const int angleStep = 2;

void setup() {
  Serial.begin(115200);

  pinMode(trigPin, OUTPUT);
  pinMode(echoPin, INPUT);

  myServo.setPeriodHertz(50);
  myServo.attach(servoPin, 500, 2400);
  myServo.write(minAngle);

  delay(500);
}

float getDistance() {
  digitalWrite(trigPin, LOW);
  delayMicroseconds(2);

  digitalWrite(trigPin, HIGH);
  delayMicroseconds(10);
  digitalWrite(trigPin, LOW);

  unsigned long duration = pulseIn(echoPin, HIGH, 30000);

  if (duration == 0) {
    return -1;
  }

  float distance =
      (duration * speedOfSound) / 2.0;

  if (distance > maxDistance || distance < 2) {
    return -1;
  }

  return distance;
}

void scan(int angle) {
  myServo.write(angle);
  delay(40);
  float distance = getDistance();

  Serial.print(angle);
  Serial.print(",");
  Serial.println(distance, 2);

  delay(60);
}

void loop() {
  for (int angle = minAngle;
       angle <= maxAngle;
       angle += angleStep) {

    scan(angle);
  }

  for (int angle = maxAngle - angleStep;
       angle >= minAngle;
       angle -= angleStep) {

    scan(angle);
  }
}