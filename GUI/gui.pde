import processing.serial.*;

Serial esp32;

int angle = 0;
float distance = -1;

float maxDistance = 200;
float[] detectedDistances = new float[181];
int[] detectionTimes = new int[181];

float radarRadius;
float centerX;
float centerY;

void setup() {
  size(1000, 650);
  smooth();

  printArray(Serial.list());
  esp32 = new Serial(this, "COM7", 115200);
  esp32.bufferUntil('\n');

  radarRadius = width * 0.44;
  centerX = width / 2;
  centerY = height - 100;

  for (int i = 0; i <= 180; i++) {
    detectedDistances[i] = -1;
  }
}

void draw() {
  background(0, 15, 5);
  drawRadar();
  drawSweep();
  drawObjects();
  drawInformation();
}

void serialEvent(Serial port) {
  String data = port.readStringUntil('\n');

  if (data == null) return;

  data = trim(data);
  String[] values = split(data, ',');

  if (values.length != 2) return;

  int newAngle = int(values[0]);
  float newDistance = float(values[1]);

  if (newAngle < 0 || newAngle > 180) return;

  angle = newAngle;
  distance = newDistance;

  detectedDistances[angle] = distance;
  detectionTimes[angle] = millis();
}

void drawRadar() {
  stroke(0, 120, 45);
  strokeWeight(1);
  noFill();

  for (int d = 40; d <= maxDistance; d += 40) {

    float r = map(d, 0, maxDistance, 0, radarRadius);

    arc(centerX, centerY,
        r * 2, r * 2, PI, TWO_PI);

    fill(0, 180, 70);
    textSize(12);
    textAlign(CENTER);
    text(d + " cm", centerX + r, centerY + 20);

    noFill();
  }

  for (int a = 0; a <= 180; a += 30) {

    float rad = radians(a);

    float x = centerX + radarRadius * cos(rad);
    float y = centerY - radarRadius * sin(rad);

    stroke(0, 120, 45);
    line(centerX, centerY, x, y);

    float labelX =
        centerX + (radarRadius + 25) * cos(rad);

    float labelY =
        centerY - (radarRadius + 25) * sin(rad);

    fill(0, 220, 80);
    textAlign(CENTER, CENTER);
    text(a + "°", labelX, labelY);
  }
}

void drawSweep() {
  for (int i = 20; i >= 0; i--) {

    float a = angle - i;

    if (a < 0 || a > 180) continue;

    float rad = radians(a);

    float x = centerX + radarRadius * cos(rad);
    float y = centerY - radarRadius * sin(rad);

    stroke(0, 255, 80, map(i, 0, 20, 255, 0));
    strokeWeight(2);

    line(centerX, centerY, x, y);
  }
}

void drawObjects() {
  noStroke();

  for (int a = 0; a <= 180; a++) {

    float d = detectedDistances[a];

    if (d < 2 || d > maxDistance) continue;

    int age = millis() - detectionTimes[a];

    if (age > 25000) continue;

    float r = map(d, 0, maxDistance, 0, radarRadius);
    float rad = radians(a);

    float x = centerX + r * cos(rad);
    float y = centerY - r * sin(rad);

    float opacity = map(age, 0, 25000, 255, 0);

    fill(255, 40, 40, opacity);
    ellipse(x, y, 9, 9);
  }
}

void drawInformation() {
  fill(0, 255, 80);
  textAlign(LEFT);

  textSize(25);
  text("ESP32 ULTRASONIC SONAR", 25, 40);

  textSize(20);
  text("Angle: " + angle + "°", 30, height - 35);

  if (distance >= 0) {
    text("Distance: " + nf(distance, 0, 2) + " cm",
         300, height - 35);
  } else {
    text("Distance: Out of range",
         300, height - 35);
  }

  text("Range: 200 cm", 790, height - 35);
}
