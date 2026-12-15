abstract class Phase {
    Constellation target;
    int hintLevel = 0;
    int maxHints = 0;
    int penalty = 0;

    Phase(Constellation c) {target = c;}

    abstract void display();
    abstract void mousePressed();
    abstract void keyPressed();
    abstract boolean isComplete();
    abstract int hintCost(int k); // cost of the k-th hint
    void onHint(int level) {}

    int hintsUsed = 0;

    void requestHint() {
        if (hintLevel >= maxHints) return;
        hintLevel++;
        hintsUsed++;
        penalty += hintCost(hintLevel);
        onHint(hintLevel);
    }
}