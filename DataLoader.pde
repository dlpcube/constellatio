// DataLoader.pde — reads data/constellations.json and turns it into Constellation objects
// Caluclated by python file using build_constellations.py (on github) into a reliable .json format
// Does not calculate the links between stars; 

class DataLoader {

  ArrayList<Constellation> loadAll(String file) {
    ArrayList<Constellation> list = new ArrayList<Constellation>();
    JSONArray arr = loadJSONObject(file).getJSONArray("constellations");
    JSONObject infoFile = loadJSONObject("info.json"); // where the paragaph text lives

    for (int i = 0; i < arr.size(); i++) {

      // creating JSON object
      JSONObject o = arr.getJSONObject(i);
      Constellation c = new Constellation(o.getString("name"), o.getString("season"));
      JSONArray paras = infoFile.getJSONArray(c.name);

      if (paras != null) for (int k = 0; k < paras.size(); k++) c.info.add(paras.getString(k));

      c.isBonus = o.getBoolean("bonus");
      c.title   = o.getString("title", "");
      c.nycText = o.getJSONObject("nyc").getString("text", "");

      // figure stars
      JSONArray stars = o.getJSONArray("stars");
      for (int j = 0; j < stars.size(); j++) {
        JSONObject s = stars.getJSONObject(j);
        Star st = new Star(s.getString("name"), s.getFloat("x"), s.getFloat("y"), s.getFloat("mag"));
        st.col = hexColor(s.getString("color"));
        c.addStar(st);
      }

      // links: pairs of indices into stars
      JSONArray links = o.getJSONArray("links");
      for (int j = 0; j < links.size(); j++) {
        JSONArray p = links.getJSONArray(j);
        c.addLink(p.getInt(0), p.getInt(1));
      }

      // quiz stars: indices into stars
      JSONArray quiz = o.getJSONArray("quiz");
      for (int j = 0; j < quiz.size(); j++) c.quizStars.add(c.stars.get(quiz.getInt(j)));

      // real background stars (replaces the random decoys)
      
      JSONArray field = o.getJSONArray("field");
      for (int j = 0; j < field.size(); j++) {
        JSONObject f = field.getJSONObject(j);
        Star fs = new Star(f.getString("name", ""), f.getFloat("x"), f.getFloat("y"), f.getFloat("mag"));
        fs.col = hexColor(f.getString("color"));
        c.field.add(fs);
      }

      list.add(c);
    }
    return list;
  }

  // "#ffe1c8" -> Processing color
  color hexColor(String hex) {
    return unhex("FF" + hex.substring(1));
  }
}
