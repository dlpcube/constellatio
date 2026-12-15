Constellation orion;
Phase phase;
int step = 0;

void setup() {
  size(1200, 800);
  textFont(createFont("Arial", 14));
  orion = new DataLoader().loadAll("constellations.json").get(2);
  phase = new TracePhase(orion);
}

void draw() {
  background(5, 8, 20);
  phase.display();
  if (phase.isComplete()) {
    step++;
    if (step == 1) phase = new NamePhase(orion);
    else if (step == 2) phase = new StarNamePhase(orion);
    else { fill(255, 210, 120); textAlign(CENTER, TOP); textSize(20); text("Orion complete!", width / 2, 20); step = 2; }
  }
}

void mousePressed() { phase.mousePressed(); }
void keyPressed()   { phase.keyPressed(); if (key == TAB) key = 0; }
