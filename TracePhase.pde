// drawing in the figure

class TracePhase extends Phase {
    Star selected = null;
    ArrayList<Link> userLinks = new ArrayList<Link>();
    ArrayList<Mistake> mistakes = new ArrayList<Mistake>();
    final int FADE_MS = 1000; // how long to fade out mistakes

    int wrongClicks = 0;

    int flashUntil = 0; // hint 1: show figure briefly
    Link ghostLink = null; // hint 3: one faint line
    boolean ghostAll = false; // hint 4: all remaining lines

    TracePhase(Constellation c) {
        super(c);
        maxHints = 4;
        select(brightest()); // anchor star: start from the brightest star
    }
    
    int hintCost(int k) {
    int[] cost = {0, 10, 15, 25, 50};
    return cost[k];
    }

    void onHint(int level) {
        if (level == 1) flashUntil = millis() + 1000; // show figure for 1 second
        // level 2 (pulse next star) is drawn live in display()
        else if (level == 3) ghostLink = nextLink(); // show one link
        else if (level == 4) ghostAll = true; // show all remaining links
    }

    void wrong(Star a, Star b) {
        wrongClicks++;
        mistakes.add(new Mistake(a,b));
    }

    void display() {
        // show figure if hint 1 is active or if phase is complete
        target.display(millis() < flashUntil || isComplete());

        //ghost hints
        stroke(120,160,255,70); strokeWeight(1);
        for (Link l: target.links) if (!drawn(l) && (ghostAll || l == ghostLink)) l.display();

        // player's correct lines
        stroke(255,210,120); strokeWeight(2);
        for (Link l : userLinks) l.display();

        // rubberband line from selected star to mouse
        if(selected != null && !isComplete()) {
            stroke(255,210,120,100); strokeWeight(1);
            line(selected.x, selected.y, mouseX, mouseY);
        }

        // flash red on wrong clicks
        for (int i = mistakes.size() - 1; i >= 0; i--) {
            Mistake m = mistakes.get(i);
            float age = millis() - m.t;
            if(age > FADE_MS) { 
                mistakes.remove(i); 
                continue; }
            float alpha = 255 * (1 - age / FADE_MS);
            stroke(255,80,80, alpha); strokeWeight(2); noFill();
            if (m.a != null) line(m.a.x, m.a.y, m.b.x, m.b.y);
            else circle(m.b.x, m.b.y, m.b.r * 2 + 12);
        }

        // hint 2: pulse the next star to click

        if (hintLevel >= 2 && !isComplete()) {
            Link n = nextLink();
            if(n != null) {
                Star s = (n.a == selected) ? n.b : n.a;
                float pr = s.r * 2 + 10 + 6 * sin(millis() * 0.008);
                noFill(); stroke(120,255,180); strokeWeight(1.5);
                circle(s.x,s.y,pr);
            }
        }

        // HUD - Heads Up Display
        fill(200); noStroke(); textAlign(LEFT,BOTTOM);
        text("Links " + userLinks.size() + "/" + target.links.size()
            + "  Mistakes: " + wrongClicks
            + "  Hints: " + hintLevel + "/" + maxHints + " (-" + penalty + ")"
            + "  [TAB] hint", 12, height - 12);
    }

    /* Input handling */

    void mousePressed(){
        if (isComplete()) return;
        Star s = target.starAt(mouseX, mouseY);

        if (s == null) { select(null); return;}
        if (target.isField(s)) { wrong(selected, s); return;}
        if (selected == null || selected == s) {select(s); return;}

        if (target.hasLink(selected, s)) {
            if (!drawnPair(selected, s)) {
                userLinks.add(new Link(selected, s));
            }
            select(s);
        }
        else { wrong(selected,s);}
    }
    void keyPressed() {
        if (key == TAB) requestHint();
    }

    boolean isComplete() {
        return userLinks.size() == target.links.size();
    }

    /* Helpers */

    boolean hasRemainingLinks(Star s) {
        for (Link l : target.links) {
            if(!drawn(l) && (l.a == s || l.b == s)) return true;
        }
        return false;
    }

    void select(Star s) {
        if (selected != null) selected.highlighted = false;
        selected = (s != null && hasRemainingLinks(s)) ? s : null;
        if (selected != null) selected.highlighted = true;
    }
    

    boolean drawn(Link l) { return drawnPair(l.a,l.b);}

    boolean drawnPair(Star a, Star b) {
        for (Link u: userLinks) if (u.matches(a,b)) return true;
        return false;
    }

    // next undrawn link , preferring one attached to the selected star

    Link nextLink() {
        if (selected != null) {
            for (Link l : target.links) {
                if (!drawn(l) && (l.a == selected || l.b == selected)) return l;
            }
        }
        for (Link l : target.links) if (!drawn(l)) return l;
        return null;
    }

    Star brightest() {
        Star b = target.stars.get(0);
        for (Star s : target.stars) if (s.mag < b.mag) b = s;
        return b;
    }
}

class Mistake {
  Star a, b; int t;
  Mistake(Star a, Star b) { this.a = a; this.b = b; t = millis(); }
}
