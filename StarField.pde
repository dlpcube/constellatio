class StarField {
    int count;
    float[] x,y,s,ph;

    StarField(int n, float h) {
        count = n;
        x = new float[n];
        y = new float[n];
        s = new float[n];
        ph = new float[n];
        
        for (int i = 0; i < n; i++) {
            x[i] = random(width); y[i] = random(h);
            s[i] = random(0.5, 1.4); ph[i] = random(TWO_PI);
        } 
    }

    void display() {
        noStroke();
        for (int i = 0; i < count; i ++) {
            fill(255,40 + 30 * sin(frameCount * 0.03 + ph[i]));
            circle(x[i], y[i], s[i]);
        }

    }
}