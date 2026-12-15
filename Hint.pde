class Hint {
    String answer;
    boolean[] shown; // which characters are visible
    int h; // hidden letters at start
    int level = 0; // k-th hint level

    Hint(String answer) {
        this.answer = answer;
        int n = answer.length();
        shown = new boolean[n];

        for (int i = 0; i < n; i++) {
            char ch = answer.charAt(i);
            boolean wordStart = (i == 0) || !Character.isLetter(answer.charAt(i - 1));
            boolean wordEnd = (i == n - 1) || !Character.isLetter(answer.charAt(i + 1));

            // spaces / punctation always visible

            shown[i] = !Character.isLetter(ch) || wordStart || wordEnd;
            if (!shown[i]) h++;
        }
    }
    String masked() {
        String out = "";
        for (int i = 0; i < answer.length(); i++) {
            char ch = answer.charAt(i);
            if (ch == ' ') out += "   ";
            else out += (shown[i] ? ch: '_') + " ";
        }
        return out.trim();
    }

    void revealMore() {
        for (int i = 0; i < shown.length; i++) {
            if (!shown[i]) {
                shown[i] = true;
                level++;
                return;
            }
        }
    }

    // P(k) = 100 * k(k + 1) / (h(h + 1))

    int totalPenalty(int k) {
        if (h == 0) return 0;
        return round(100f * k * (k + 1) / (h * (h + 1)));
    }

    int costOf(int k) 
    {
        return totalPenalty(k) - totalPenalty(k -1);
    }

    boolean matches(String input) {
        return input.trim().replaceAll("\\s+", " ").equalsIgnoreCase(answer);
    }
}
