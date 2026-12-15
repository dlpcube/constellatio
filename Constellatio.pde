Constellation orion;
boolean showLines = false;

TracePhase trace;

void setup() {
    size(1000,700);
    textFont(createFont("Arial", 14));

    trace = new TracePhase(new DataLoader().loadAll("constellations.json").get(2)); 
    // Orion is the 3rd constellation in the JSON file
}

void draw() {
    background(5,8,20);
    trace.display();
    if (trace.isComplete()) {
        fill(255,210,120);
        textAlign(CENTER, TOP);
        text("Orion complete!", width / 2, 20);
    }
}

void mousePressed() {
    println("main click", mouseX, mouseY);
    trace.mousePressed();
}
void keyPressed() {
    trace.keyPressed(); 
    if (key == TAB) key = 0;
}
