class NamePhase extends Phase {
    Hint hint;
    String input = "";
    int wrongThis = 0;
    int wrongGuesses = 0;
    int points = 0;
    boolean solved = false;
    int solvedAt = 0;
    int badUntil = 0;
    String msg = "";
    int msgUntil = 0;

    NamePhase(Constellation c) {
        super(c);
        startAnswer(c.name);
    }

    void startAnswer(String ans) {
        hint = new Hint(ans);
        hintLevel = 0;
        maxHints = hint.h;
        input = "";
        wrongThis = 0;
    }

    String prompt() {return "Name this constellation";}

    int hintCost(int k) {return hint.costOf(k);}
    void onHint(int level) {hint.revealMore();}

    /* input */

    void mousePressed() {}

    void keyPressed() {
        if (solved) return;
        if (key == TAB) requestHint();
        else if ( key == BACKSPACE) { if (input.length() > 0) input = input.substring(0, input.length() - 1);}
        else if ( key == ENTER) submit();
        else if ( key != CODED && input.length() < 30 && (Character.isLetter(key) || key == ' ' || key == '\'' || key == '-')) {input += key;}
    }

    void submit() {
        if (input.trim().length() == 0) return;
        if (hint.matches(input)) {
            int earned = max(0,100 - hint.totalPenalty(hint.level) - 10 * wrongThis);
            points += earned;
            msg = hint.answer + "   +" + earned;
            msgUntil = millis() + 1200;
            onCorrect();
        }
        else {
            wrongThis++;
            wrongGuesses++;
            badUntil = millis() + 600;
            input = "";
        }
    }

    void onCorrect() {
        solved = true;
        solvedAt = millis();
    }

    boolean isComplete() {
        return solved && millis() - solvedAt > 1200;
    }

    /* Drawing */

    void display() {
        target.display(true);
        drawQuestion();
    }

    void drawQuestion() {
        float cx = width / 2;
        float top = 620; 
        noStroke();
        fill(8,11,26);
        rect(0, top, width, height - top);

        float y = top + 25;
        // rectMode(CORNER);
        // rect(0,y-50,width,height - (y - 50));

        textAlign(CENTER, CENTER);

        if (millis() < msgUntil) { fill(120, 255, 160); textSize(16); text(msg, cx, y - 30); }
        fill(220); textSize(18); text(prompt(), cx, y);
        fill(255, 210, 120); textSize(22); text(hint.masked(), cx, y + 32);

        boolean bad = millis() < badUntil;
        stroke(bad ? color(255, 80, 80) : solved ? color(120, 255, 160) : color(120, 160, 255));
        strokeWeight(1.5); fill(10, 14, 30);
        rectMode(CENTER); rect(cx, y + 72, 360, 36, 6); rectMode(CORNER);

        String caret = (!solved && (frameCount / 30) % 2 == 0) ? "|" : "";
        fill(255); textSize(18); text(input + caret, cx, y + 72);

        fill(200); textSize(14); textAlign(LEFT, BOTTOM);
        text("Points " + points + "   Wrong " + wrongGuesses
          + "   Hints " + hintLevel + "/" + maxHints + " (-" + penalty + ")"
          + "   [TAB] hint   [ENTER] submit", 12, height - 12);
    }
}
