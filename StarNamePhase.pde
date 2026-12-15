class StarNamePhase extends NamePhase {
    int idx = 0;

    StarNamePhase(Constellation c) {
        super(c);
        startAnswer(current().name);
    }

    Star current() {
        return target.quizStars.get(idx);
    }

    String prompt() {
        return "Name the highlighted star (" + (idx + 1) + "/" + target.quizStars.size() + ")";
    }

    void onCorrect() {
        if (idx + 1 < target.quizStars.size()) {
            idx++;
            startAnswer(current().name);
        }
        else{
            super.onCorrect();
        }
    }

    void display() {
        target.display(true);
        Star s = current();
        noFill();
        stroke(120,255,180);
        strokeWeight(1.5);
        circle(s.x,s.y,s.r * 2 + 14 + 5 * sin(millis() * 0.006));
        drawQuestion();
    }
}