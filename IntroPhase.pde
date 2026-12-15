class IntroPhase extends Phase {
  int flashMs; // how long the outline shows
  final int FADE_MS = 400;
  int flashStart = -1; // -1 = still reading the card

  IntroPhase(Constellation c) {
    super(c);
    flashMs = constrain(1200 + 60 * c.links.size(), 1500, 3000);
  }

  int hintCost(int k) { return 0; }

  void mousePressed() { begin(); }
  void keyPressed() { if (key == ENTER || key == RETURN || key == ' ') begin(); }
  void begin() { if (flashStart < 0) flashStart = millis(); }

  boolean isComplete() { return flashStart >= 0 && millis() - flashStart > flashMs; }

  void display() {
    target.display(false);

    if (flashStart >= 0) {
      float t = millis() - flashStart;
      float a = 230;
      if (t < 150) a = 230 * t / 150; // quick fade in
      else if (t > flashMs - FADE_MS) a = 230 * (flashMs - t) / FADE_MS;  // fade out
      stroke(120, 160, 255, max(0, a)); strokeWeight(1.8);
      for (Link l : target.links) l.display();
    }
    drawCard();
  }

  void drawCard() {
    float top = 620, cx = width / 2;
    noStroke(); fill(8, 11, 26); rect(0, top, width, height - top);
    stroke(40, 50, 90); line(0, top, width, top);

    textAlign(CENTER, TOP);
    textFont(serifFont); fill(255, 100, 120); textSize(36);
    text(target.name, cx, top + 12);

    textFont(sansFont);
    fill(200); textSize(16);
    text(target.title + "   ·   " + target.season + " constellation", cx, top + 58);
    fill(170); textSize(15);
    text("From New York City: " + target.nycText, cx - 540, top + 86, 1080, 44);

    textSize(15);
    if (flashStart < 0) {
      fill(255, 100, 120);
      text("Memorize the shape: it appears only briefly.   Press ENTER or click to reveal it.", cx, top + 142);
    } else {
      fill(150); text("Memorize it...", cx, top + 142);
    }
  }
}