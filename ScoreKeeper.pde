class ScoreKeeper {
  class Result {
    String name, season;
    int trace, starP, mistakes, hints, maxPoints;
    Result(Constellation c) {
      name = c.name; season = c.season;
      maxPoints = 100 + 100 * c.quizStars.size();   // trace + 3 stars = 400
    }
    int total() { return trace + starP; }
  }

  ArrayList<Result> results = new ArrayList<Result>();
  Result current;

  void begin(Constellation c) { current = new Result(c); }

  void recordTrace(TracePhase t) {
    current.trace = max(0, 100 - t.penalty - 5 * t.wrongClicks);
    current.mistakes += t.wrongClicks;
    current.hints += t.hintsUsed;
  }

  void recordStars(StarNamePhase p) {
    current.starP = p.points;
    current.mistakes += p.wrongGuesses;
    current.hints += p.hintsUsed;
  }

  void finish() { results.add(current); }

  int total()    { int t = 0; for (Result r : results) t += r.total();   return t; }
  int maxTotal() { int t = 0; for (Result r : results) t += r.maxPoints; return t; }
  int mistakes() { int t = 0; for (Result r : results) t += r.mistakes;  return t; }
  int hints()    { int t = 0; for (Result r : results) t += r.hints;     return t; }
  float percent() { return maxTotal() == 0 ? 0 : 100.0 * total() / maxTotal(); }

    /* How points work for each constellation:
        Trace: 100, minus hint cost, minus 5 for each wrong click
        Name: 100 minus P(k), minus 10 for each wrong guess.
     */
}
