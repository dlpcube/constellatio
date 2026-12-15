class Link {
    Star a, b;
    Link(Star a, Star b) {
        this.a = a; this.b = b;
    }

    boolean matches(Star p, Star q) {
        return (a == p && b == q) || (a == q && b == p);
    }

    void display() {
        // Draw a line between the two stars
        line(a.x,a.y,b.x,b.y);
    }
}