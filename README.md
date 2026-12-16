## How to run

Open folder in Processing and run Constellatio.pde

## UML Diagram

```mermaid

classDiagram
  direction TB

  class constellatio {
    <<main sketch>>
    GameManager game
    PFont serifFont
    PFont sansFont
    +setup()
    +draw()
    +mousePressed()
    +keyPressed()
  }

  class GameManager {
    -float PLAY_H
    -ArrayList~Constellation~ main
    -Constellation bonus
    -int index
    -boolean inBonus
    -int infoPage
    -GameState state
    -Phase phase
    -ScoreKeeper score
    -StarField sky
    +reset()
    +current() Constellation
    +bonusUnlocked() boolean
    +startConstellation()
    +update()
    +nextPhase()
    +nextConstellation()
    +nextInfoPage()
    +mousePressed()
    +keyPressed()
    +display()
    -drawMenu()
    -drawTopBar()
    -drawStrip()
    -drawResult()
    -drawComplete()
    -liveScore() int
  }

  class GameState {
    <<enumeration>>
    MENU
    INTRO
    TRACE
    NAME_STARS
    RESULT
    COMPLETE
  }

  class DataLoader {
    +loadAll(String file) ArrayList~Constellation~
    -hexColor(String hex) color
  }

  class StarField {
    -int count
    -float[] x, y, s, ph
    +display()
  }

  class ScoreKeeper {
    -ArrayList~Result~ results
    -Result current
    +begin(Constellation c)
    +recordTrace(TracePhase t)
    +recordStars(StarNamePhase p)
    +finish()
    +total() int
    +maxTotal() int
    +mistakes() int
    +hints() int
    +percent() float
  }

  class Result {
    <<inner class of ScoreKeeper>>
    String name
    String season
    int trace
    int starP
    int mistakes
    int hints
    int maxPoints
    +total() int
  }

  class Constellation {
    String name
    String season
    String title
    String nycText
    boolean isBonus
    ArrayList~Star~ stars
    ArrayList~Link~ links
    ArrayList~Star~ quizStars
    ArrayList~Star~ field
    ArrayList~String~ info
    +addStar(Star s)
    +addLink(int i, int j)
    +display(boolean showLines)
    +hasLink(Star p, Star q) boolean
    +starAt(float mx, float my) Star
    +isField(Star s) boolean
  }

  class Star {
    String name
    float x, y
    float mag
    float r
    color col
    boolean highlighted
    +display()
    +isHit(float mx, float my) boolean
  }

  class Link {
    Star a
    Star b
    +matches(Star p, Star q) boolean
    +display()
  }

  class Phase {
    <<abstract>>
    #Constellation target
    #int hintLevel
    #int maxHints
    #int penalty
    #int hintsUsed
    +display()*
    +mousePressed()*
    +keyPressed()*
    +isComplete()* boolean
    +hintCost(int k)* int
    +onHint(int level)
    +requestHint()
  }

  class IntroPhase {
    -int flashMs
    -int FADE_MS
    -int flashStart
    -begin()
    -drawCard()
  }

  class TracePhase {
    -Star selected
    -ArrayList~Link~ userLinks
    -ArrayList~Mistake~ mistakes
    -int wrongClicks
    -int flashUntil
    -Link ghostLink
    -boolean ghostAll
    -select(Star s)
    -wrong(Star a, Star b)
    -drawn(Link l) boolean
    -drawnPair(Star a, Star b) boolean
    -hasRemainingLinks(Star s) boolean
    -nextLink() Link
    -brightest() Star
  }

  class Mistake {
    Star a
    Star b
    int t
  }

  class NamePhase {
    #Hint hint
    #String input
    #int wrongThis
    #int wrongGuesses
    #int points
    #boolean solved
    #startAnswer(String ans)
    #prompt() String
    #submit()
    #onCorrect()
    #drawQuestion()
  }

  class StarNamePhase {
    -int idx
    -current() Star
  }

  class Hint {
    String answer
    boolean[] shown
    int h
    int level
    +masked() String
    +revealMore()
    +totalPenalty(int k) int
    +costOf(int k) int
    +matches(String input) boolean
  }

  constellatio "1" *-- "1" GameManager
  GameManager "1" *-- "1" StarField
  GameManager "1" *-- "1" ScoreKeeper
  GameManager "1" o-- "11" Constellation : 10 main + 1 bonus
  GameManager "1" --> "0..1" Phase : current phase
  GameManager --> GameState
  GameManager ..> DataLoader : uses
  DataLoader ..> Constellation : creates

  ScoreKeeper "1" *-- "many" Result
  ScoreKeeper ..> TracePhase : reads score
  ScoreKeeper ..> StarNamePhase : reads score

  Constellation "1" *-- "many" Star : stars, field
  Constellation "1" *-- "many" Link
  Constellation "1" o-- "3" Star : quizStars
  Link "1" --> "2" Star

  Phase <|-- IntroPhase
  Phase <|-- TracePhase
  Phase <|-- NamePhase
  NamePhase <|-- StarNamePhase
  Phase "many" --> "1" Constellation : target

  TracePhase "1" *-- "many" Link : userLinks
  TracePhase "1" *-- "many" Mistake
  Mistake --> Star
  NamePhase "1" *-- "1" Hint
```
