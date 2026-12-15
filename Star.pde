class Star {
    String name;
    float x, y, mag;
    float r; // radius of star
    boolean highlighted = false;
    color col = color(255); // default color is white

    // Constructor
    Star(String name, float x, float y, float mag) {
        this.name = name; this.x = x; this.y = y; this.mag = mag;
        r = constrain(map(mag, -1.5, 5, 7, 1.8), 1.8, 7);
        // radius is mapped from magnitude, constrained to a minimum of 1.8 and a maximum of 7
    }

    void display() {
        noStroke();
        fill(col);
        circle(x,y,r*2);

        if (highlighted) {
            noFill(); stroke(255,220,120); strokeWeight(1.5);
            circle(x,y,r*2 + 10);
        }
    }

    boolean isHit(float mx, float my) {
        return dist(mx,my,x,y) < r;
    }
}