// Listening Heat
// Every play is a soft glowing circle. Rows are days of the week, the horizontal
// axis is time of day. Where circles overlap their light adds up, so the busiest
// listening times burn hotter. A bigger glow means a track I replayed.
// A small dot marks the exact moment of each play: white = heard once,
// blue = a track I played more than once.

String[] lines;                                   // each row of the data file
ArrayList<Play> plays = new ArrayList<Play>();    // one Play object per row
String[] dayNames = {"Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"};

float leftM = 90, rightM = 50, topM = 100, bottomM = 80;
float rowH;
float glowScale = 1.0;    // changed with the < and > keys
int startFrame = 0;
Play hovered = null;

void setup() {
  size(1100, 650);
  textFont(createFont("SansSerif", 14));
  rowH = (height - topM - bottomM) / 7.0;

  // -- load every row of the file into an array of Strings:
  lines = loadStrings("listening_data.csv");

  // -- start at 1 to skip the header row, then create one Play object per row:
  for (int i = 1; i < lines.length; i++) {
    String[] tokens = split(lines[i], ",");
    if (tokens.length < 3) continue;          // ignore any blank line

    int day = int(tokens[0]);                 // 0 = Monday ... 6 = Sunday
    float minutes = float(tokens[1]);         // minutes since midnight
    String title = tokens[2];

    plays.add(new Play(day, minutes, title));
  }
  println("Plays created: " + plays.size());

  // -- count how many times each track appears, and tell each Play object:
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

void draw() {
  background(12, 8, 20);
  drawGrid();

  // -- pass 1: additive blending, so overlapping glows add up into "heat":
  blendMode(ADD);
  for (Play p : plays) {
    p.display();
  }
  blendMode(BLEND);

  // -- find the play closest to the mouse:
  hovered = null;
  float best = 16;
  for (Play p : plays) {
    float d = dist(mouseX, mouseY, p.position.x, p.position.y);
    if (d < best) {
      best = d;
      hovered = p;
    }
  }
  // -- if the hovered play is a replayed track, join it to every other play of the same track:
  if (hovered != null && hovered.repeats > 1) {
    stroke(80, 200, 255, 160);
    strokeWeight(1.5);
    for (Play p : plays) {
      if (p != hovered && p.title.equals(hovered.title)) {
        line(hovered.position.x, hovered.position.y, p.position.x, p.position.y);
      }
    }
  }
  // -- pass 2: a small dot on top of each glow so every play stays visible:
  for (Play p : plays) {
    p.displayDot();
  }

  drawTitle();
  if (hovered != null) drawTooltip(hovered);
}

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

void drawTitle() {
  noStroke();
  fill(255, 230);
  textAlign(CENTER, CENTER);
  textSize(22);
  text("When do I listen to music?", width / 2, 36);
  textSize(12);
  fill(255, 140);
  text(plays.size() + " plays  |  brighter = more listening  |  bigger glow = a replayed track", width / 2, 62);

  // -- legend for the two dot colours:
  float ly = 82;
  float lx = width / 2 - 150;
  fill(255, 255, 255, 220);
  ellipse(lx, ly, 7, 7);
  fill(255, 140);
  textAlign(LEFT, CENTER);
  text("played once", lx + 10, ly);
  fill(80, 200, 255, 230);
  ellipse(lx + 120, ly, 7, 7);
  fill(255, 140);
  text("a track I replayed", lx + 130, ly);

  textAlign(CENTER, CENTER);
  text("click to replay  |  < and > change the glow size", width / 2, height - 20);
}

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

void mousePressed() {
  startFrame = frameCount;   // replay the fade-in
}

void keyPressed() {
  if (key == '>') glowScale = glowScale * 1.1;
  if (key == '<') glowScale = glowScale / 1.1;
}
