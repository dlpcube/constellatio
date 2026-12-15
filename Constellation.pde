class Constellation {
    String name, season;
    boolean isBonus = false;
    
    String title = "";
    String nycText = "";
    ArrayList<String> info = new ArrayList<String>();
    ArrayList<Star> stars = new ArrayList<Star>();
    ArrayList<Link> links = new ArrayList<Link>();
    ArrayList<Star> quizStars = new ArrayList<Star>();
    ArrayList<Star> field = new ArrayList<Star>();

    // Constructor
    Constellation(String name, String season) {
        this.name = name; this.season = season;
    }

    void addStar(Star s) {
        stars.add(s);
    }

    // Add a link between two stars by their indices in the stars ArrayList
    // get() method retrives an element from an ArrayList by its index
    void addLink(int i, int j) {
        links.add(new Link(stars.get(i), stars.get(j)));
    }

    void display(boolean showLines) {
        if (showLines) {
            stroke(120,160,255,180); strokeWeight(1);
            for(Link l : links) {
                l.display(); // invokes the display() method of the Link class
            }
        }
        for (Star s : field){ 
            s.display();}
        for (Star s: stars) {
            s.display(); // invokes the display() method of the Star class
        }
    }


    boolean isField(Star s) { return field.contains(s); }



    /* Checks if a link exists between two stars; returns true if it does, false otherwise */
    boolean hasLink(Star p, Star q) {
        for (Link l : links) if (l.matches(p,q)) return true;
        return false;
    }

    /* Declares a method that returns a Star object. 
       Loops through the stars ArrayList and checks if mouse position is over that star using the isHit()
       method of the Star class.
       If it is, return that star. If no stars are hit, return null. */
    Star starAt(float mx, float my) {
        Star best = null; float bestD = 9999;
        for (Star s: stars) {
            float d = dist(mx,my,s.x,s.y);
            if (d < s.r + 8 && d < bestD) {
                bestD = d;
                best = s;
            }
        }
        for (Star s: field) {
            float d = dist(mx,my,s.x,s.y);
            if (d < s.r + 8 && d < bestD) {
                bestD = d;
                best = s;
            }
        }
        return best;
    }

}
