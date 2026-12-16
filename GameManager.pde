/* The Game Manager */
class GameManager {
  final float PLAY_H = 620;
  int infoPage = 0;

  ArrayList<Constellation> main = new ArrayList<Constellation>();
  Constellation bonus;
  int index = 0;
  boolean inBonus = false;

  GameState state = GameState.MENU;
  Phase phase = null;
  ScoreKeeper score = new ScoreKeeper();
  StarField sky;

  GameManager() {
    reset();
  }

  void reset() {
    main.clear();
    bonus = null;
    for (Constellation c : new DataLoader().loadAll("constellations.json")) {
      if (c.isBonus) bonus = c;
      else main.add(c);
    }
    index = 0;
    inBonus = false;
    infoPage = 0;
    score = new ScoreKeeper();
    sky = new StarField(250, PLAY_H);
    state = GameState.MENU;
    phase = null;
  }

  Constellation current() {
    return inBonus ? bonus : main.get(index);
  }

  boolean bonusUnlocked() {
    return bonus != null && score.percent() >= 70;
  }

  /* Flow */

  void startConstellation() {
    score.begin(current());
    state = GameState.INTRO;
    phase = new IntroPhase(current());
  }

  void update() {
    if (phase != null && phase.isComplete()) nextPhase();
  }

  void nextPhase() {
    switch (state) {
    case INTRO:
      state = GameState.TRACE;
      phase = new TracePhase(current());
      break;
    case TRACE:
      score.recordTrace((TracePhase) phase);
      state = GameState.NAME_STARS;
      phase = new StarNamePhase(current());
      break;
    case NAME_STARS:
      score.recordStars((StarNamePhase) phase);
      score.finish();
      state = GameState.RESULT;
      phase = null;
      infoPage = 0;
      break;
    default:
      break;
    }
  }

  void nextConstellation() {
    if (inBonus) {
      state = GameState.COMPLETE;
      return;
    }
    index++;
    if (index < main.size()) startConstellation();
    else state = GameState.COMPLETE;
  }

  void nextInfoPage() {
    if (infoPage < current().info.size() - 1) infoPage++;
    else nextConstellation();
  }

  /* Input */

  void mousePressed() {
    switch (state) {
    case MENU:
      startConstellation();
      break;
    case RESULT:
      nextInfoPage();
      break;
    case COMPLETE:
      break;
    default:
      phase.mousePressed();
      break;
    }
  }

  void keyPressed() {
    boolean enter = (key == ENTER || key == RETURN);
    switch (state) {
    case MENU:
      if (enter) startConstellation();
      break;
    case RESULT:
      if (enter || (key == CODED && keyCode == RIGHT)) nextInfoPage();
      if (key == CODED && keyCode == LEFT && infoPage > 0) infoPage--;
      break;
    case COMPLETE:
      if ((key == 'b' || key == 'B') && bonusUnlocked() && !inBonus) {
        inBonus = true;
        startConstellation();
      }
      if (key == 'r' || key == 'R') reset();
      break;
    default:
      phase.keyPressed();
      break;
    }
  }

  /* Drawing */

  void display() {
    background(5, 8, 20);
    sky.display();
    textFont(sansFont); // every screen starts from the default font

    switch (state) {
    case MENU:
      drawMenu();
      break;
    case RESULT:
      current().display(true);
      drawStrip();
      drawResult();
      break;
    case COMPLETE:
      drawComplete();
      break;
    default:
      phase.display();
      drawTopBar();
      break;
    }
  }

  void drawStrip() {
    noStroke();
    fill(8, 11, 26);
    rect(0, PLAY_H, width, height - PLAY_H);
    stroke(40, 50, 90);
    line(0, PLAY_H, width, PLAY_H);
  }

  void drawTopBar() {
    String label = inBonus ? "Bonus" : "Constellation " + (index + 1) + " / " + main.size();
    String step = state == GameState.INTRO ? "Get ready"
                : state == GameState.TRACE ? "Trace " + current().name
                : "Name the stars";
    textFont(sansFont);
    fill(200);
    textSize(14);
    textAlign(LEFT, TOP);
    text(label + "   ·   " + step, 14, 12);
    textAlign(RIGHT, TOP);
    text("Score " + (score.total() + liveScore()), width - 14, 12);
  }

  int liveScore() {   // points earned so far inside the current constellation
    ScoreKeeper.Result r = score.current;
    if (r == null || state == GameState.RESULT) return 0;
    int live = r.trace;
    if (phase instanceof StarNamePhase) live += ((StarNamePhase) phase).points;
    return live;
  }

  void drawMenu() {
    textAlign(CENTER, CENTER);

    textFont(serifFont);
    fill(255, 100, 120);
    textSize(56);
    text("Constellatio", width / 2, 220);

    textFont(sansFont);
    fill(200);
    textSize(18);
    text("Trace each constellation from memory,\nthen name its brightest stars.", width / 2, 310);

    textSize(15);
    fill(160);
    text("Click a star, then a connected star, to draw lines. TAB = hint (costs points).\n"
       + "Try to avoid clicking stars not part of the constellation.", width / 2, 400);

    fill(255, 100, 120);
    textSize(20);
    text("Click or press ENTER to begin", width / 2, 500);
  }

  void drawResult() {
    ScoreKeeper.Result r = score.results.get(score.results.size() - 1);
    Constellation c = current();
    float cx = width / 2;

    // dim the sky so the text reads cleanly; figure stays faintly visible
    noStroke();
    fill(5, 8, 20, 170);
    rect(0, 0, width, PLAY_H);

    // info panel
    float pw = 940, ph = 400, px = cx - pw / 2, py = 90;
    fill(10, 14, 32, 235);
    stroke(50, 62, 110);
    strokeWeight(1);
    rect(px, py, pw, ph, 12);

    textAlign(CENTER, TOP);
    textFont(serifFont);
    fill(255, 100, 120);
    textSize(32);
    text(c.name, cx, py + 22);

    textFont(serifFont);
    fill(170);
    textSize(15);
    fill(255, 100, 120);
    text(c.title + "   ·   " + c.season + " constellation", cx, py + 64);

    if (c.info.size() > 0) {
      fill(220);
      textSize(16);
      textLeading(24);
      textAlign(LEFT, TOP);
      text(c.info.get(infoPage), px + 40, py + 100, pw - 80, ph - 150);

      textAlign(CENTER, BOTTOM);
      fill(140);
      textSize(14);
      text((infoPage + 1) + " / " + c.info.size(), cx, py + ph - 16);
    }

    // score strip
    textAlign(CENTER, TOP);
    fill(200);
    textSize(16);
    text("Trace " + r.trace + "   ·   Stars " + r.starP + "   ·   Total " + r.total() + " / " + r.maxPoints, cx, PLAY_H + 40);
    fill(160);
    textSize(14);
    text("Mistakes " + r.mistakes + "   ·   Hints " + r.hints, cx, PLAY_H + 70);

    boolean last = infoPage >= c.info.size() - 1;
    fill(255, 100, 120);
    textSize(15);
    text(last ? "Click or press ENTER to continue" : "Click or press ENTER for more   ·   ← back", cx, PLAY_H + 115);
  }

  void drawComplete() {
    textAlign(CENTER, TOP);

    textFont(serifFont);
    fill(255, 210, 120);
    textSize(40);
    text("Sky complete", width / 2, 50);

    textFont(serifFont);
    fill(220);
    textSize(20);
    text("Score " + score.total() + " / " + score.maxTotal()
       + "   (" + nf(score.percent(), 0, 1) + "%)", width / 2, 110);
    textSize(15);
    fill(170);
    text("Mistakes " + score.mistakes() + "   ·   Hints " + score.hints(), width / 2, 142);

    // per-constellation table
    textAlign(LEFT, TOP);
    textSize(15);
    float tx = width / 2 - 260, ty = 190;
    for (ScoreKeeper.Result r : score.results) {
      fill(200);
      text(r.name, tx, ty);
      fill(150);
      text(r.season, tx + 170, ty);
      fill(255, 70, 120);
      text(r.total() + " / " + r.maxPoints, tx + 330, ty);
      fill(150);
      text(r.mistakes + " mistakes", tx + 430, ty);
      ty += 26;
    }

    textAlign(CENTER, TOP);
    textSize(18);
    if (!inBonus && bonus != null) {
      if (bonusUnlocked()) {
        fill(120, 100, 180);
        text("Bonus unlocked!  Press B for " + bonus.name, width / 2, ty + 30);
      } else {
        fill(150);
        text("Score 70% or more to unlock the bonus constellation", width / 2, ty + 30);
      }
    }
    fill(200);
    text("Press R to play again", width / 2, ty + 64);
  }
}
