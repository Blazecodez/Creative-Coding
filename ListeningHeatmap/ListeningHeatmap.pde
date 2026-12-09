// Listening Heatmap
// Every play is a soft glowing circle. Rows are days of the week, the horizontal
// axis is time of day. Where circles overlap their light adds up, so the busiest
// listening times burn hotter. A bigger glow means a track I replayed.
// A small dot marks the exact moment of each play: white = heard once,
// blue = a track I played more than once.


// the data and the table loaded from the CSV, and one Play object for each row of it:
Table data;                                       // rows from the data file
ArrayList<Play> plays = new ArrayList<Play>();    // one Play object per row
String[] dayNames = {"Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"};
float leftM = 90, rightM = 50, topM = 100, bottomM = 80;
float rowH;
float glowScale = 1.0;   // changed with the < and > keys

int startFrame = 0;
Play hovered = null;
boolean showGenre = false;   // toggled with the G key

// setup runs once: loads the csv and makes a Play for every row
void setup() {
  size(1100, 650);
  textFont(createFont("SansSerif", 14));
  rowH = (height - topM - bottomM) / 7.0;

 // load the csv (weekday, time, title, artist, genre)
  data = loadTable("listening_data.csv", "header");

  // create one Play object per row, converting the time to minutes for plotting:
  for (int i = 0; i < data.getRowCount(); i++) {
    int day = data.getInt(i, "weekday");        // 0 = Monday ... 6 = Sunday
    String time = data.getString(i, "time");    // HH:MM
      String title = data.getString(i, "title"); // track title
    String genre = data.getString(i, "genre");  // track genre

    plays.add(new Play(day, time, title, genre));
  }
  println("Plays created: " + plays.size());

  // count how many times each track appears, and tell each Play object:
  for (Play p : plays) {
    int count = 0;
    for (Play other : plays) {
      if (p.title.equals(other.title)) {
        count = count + 1;
      }
    }
    p.setRepeats(count);
  }
}


// the main draw loop, called once per frame:
void draw() {
  background(12, 8, 20);
  drawGrid();

  // pass 1: draw the soft glows for each play, using additive blending so overlapping circles add up to brighter light:
  blendMode(ADD);
  for (Play p : plays) {
    p.display();
  }
  blendMode(BLEND);

  // find the circle closest to the mouse:
  hovered = null;
  float best = 16;
  for (Play p : plays) {
    float d = dist(mouseX, mouseY, p.position.x, p.position.y);
  if (d < best && p.growth() >= 0.5) {
      best = d;
      hovered = p;
    }
  }

  // if the hovered song is a replayed track, it joins it to every other play of the same track with a line:
  if (hovered != null && hovered.repeats > 1) {
    stroke(80, 200, 255, 160);
    strokeWeight(1.5);
    for (Play p : plays) {
      if (p != hovered && p.title.equals(hovered.title)) {
        line(hovered.position.x, hovered.position.y, p.position.x, p.position.y);
      }
    }
  }
  // pass 2: a small dot on top of each glow so every play stays visible:
  for (Play p : plays) {
    p.displayDot();
  }

  drawTitle();
  if (hovered != null) drawTooltip(hovered);
}

// draw the grid of days and times, with labels:
void drawGrid() {
  stroke(255, 25);
  strokeWeight(1);
  fill(255, 140);
  textAlign(RIGHT, CENTER);
  textSize(14);
  for (int d = 0; d < 7; d++) {
    float y = topM + d * rowH + rowH / 2;
    line(leftM, y, width - rightM, y);
    text(dayNames[d], leftM - 16, y);
  }

  textAlign(CENTER, TOP);
  textSize(12);
  for (int h = 0; h <= 24; h += 3) {
    float x = map(h, 0, 24, leftM, width - rightM);
    stroke(255, 15);
    line(x, topM, x, height - bottomM);
    noStroke();
    fill(255, 140);
    text(nf(h % 24, 2) + ":00", x, height - bottomM + 12);
  }
}


// draw the title and legend at the top of the screen:


void drawTitle() {
  noStroke();
  fill(255, 230);
  textAlign(CENTER, CENTER);
  textSize(22);
  text("When do I listen to music?", width / 2, 36);
  textSize(12);
  fill(255, 140);
  text(plays.size() + " plays  |  brighter = more listening  |  bigger glow = a replayed track", width / 2, 62);



  // legend for the dot colours (changes with the G key):
  float ly = 82;
  textAlign(LEFT, CENTER);
  if (showGenre) {
    String[] names = {"Anime", "Soundtrack", "J-Pop", "other"};
    float lx = width / 2 - 170;
    for (int i = 0; i < names.length; i++) {
      fill(genreColor(names[i]));
      ellipse(lx, ly, 7, 7);
      fill(255, 140);
      text(names[i], lx + 10, ly);
      lx = lx + textWidth(names[i]) + 35;
    }
  } else {
    float lx = width / 2 - 150;
    fill(255, 255, 255, 220);
    ellipse(lx, ly, 7, 7);
    fill(255, 140);
    text("played once", lx + 10, ly);
    fill(80, 200, 255, 230);
    ellipse(lx + 120, ly, 7, 7);
    fill(255, 140);
    text("a track I replayed", lx + 130, ly);
  }

// instructions that will appearat the bottom of the sketch for the keybinds:


  textAlign(CENTER, CENTER);
  text("click to replay  |  < and > change the glow size (make sure to hold Ctrl+Shift) |  G colours the dots by genre", width / 2, height - 20);
}

// draw a tooltip for the hovered song being displayed, showing the title, day, time and number of replays of the song:
void drawTooltip(Play p) {
  String t = p.title + "  (" + dayNames[p.day] + " " + p.timeString() + ")";
  if (p.repeats > 1) t += "  played " + p.repeats + "x";
  textSize(14);
  textAlign(CENTER, CENTER);
  float w = textWidth(t) + 24;
  float bx = constrain(mouseX, w / 2 + 10, width - w / 2 - 10);
  float by = max(mouseY - 30, 20);
  noStroke();
  fill(0, 200);
  rect(bx - w / 2, by - 14, w, 28, 6);
  fill(255);
  text(t, bx, by);
}


// mouse click replays the fade-in of all the plays, so the glows build up again from nothing when the user clicks the mouse
void mousePressed() {
  startFrame = frameCount;   // replay the fade-in
}


// Keyboard controls: < and > change the glow size, G toggles colouring the dots by genre


void keyPressed() {
  if (key == '>') glowScale = glowScale * 1.1;
  if (key == '<') glowScale = glowScale / 1.1;
  if (key == 'g' || key == 'G') showGenre = !showGenre;
}


//  Return a colour for each genre, used when the G key is pressed:


color genreColor(String g) {
  if (g.equals("Anime")) return color(255, 90, 200);        // pink
  if (g.equals("Soundtrack")) return color(90, 230, 120);   // green
  if (g.equals("J-Pop")) return color(255, 220, 60);        // yellow
  return color(170, 150, 255);                              // every other genre: purple
}

