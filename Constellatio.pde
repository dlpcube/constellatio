GameManager game;
PFont serifFont, sansFont;

void setup() {
  size(1200, 800);
  serifFont = createFont("Times New Roman", 56);
  sansFont  = createFont("Arial", 14);
  textFont(sansFont);
  game = new GameManager();
}

void draw() { game.update(); game.display(); }
void mousePressed() { game.mousePressed(); }
void keyPressed()   { game.keyPressed(); if (key == TAB) key = 0; }