// Listening Clock
// Each ring is a day of the week (Mon = innermost, Sun = outermost).
// Each dot is one play, placed by the time of day it started (midnight at the top).

// data file: music_history_data.csv  (columns: date, time, title, artist, Genre)
// date is month/day/year, e.g. 11/3/2026; time is HH:MM:SS

ArrayList<Play> plays = new ArrayList<Play>();
String[] dayNames = {"Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"};

float sweep = 0;          // minutes since midnight that the hand has reached (0-1440)
float sweepSpeed = 4;     // minutes per frame
Play hovered = null;

void setup() {
  size(900, 900);
  colorMode(HSB, 360, 100, 100, 100);
  textAlign(CENTER, CENTER);

  textFont(createFont("SansSerif", 14));   // SansSerif falls back to a font that can show Japanese titles

  Table table = loadTable("music_history_data.csv", "header");
  println("Rows loaded: " + table.getRowCount());

  for (TableRow row : table.rows()) {
    // columns read by position (0 = date, 1 = time, 2 = title) so the BOM at the
    // start of the file can't break the "date" header name
    String dateStr = row.getString(0);   // e.g. 11/3/2026
    String timeStr = row.getString(1);   // e.g. 17:40:51
    String title   = row.getString(2);
    if (dateStr == null || timeStr == null) continue;

    // Date -> weekday (0 = Monday)
    String[] dmy = split(dateStr.trim(), '/');       // month, day, year
    java.time.LocalDate date = java.time.LocalDate.of(int(dmy[2]), int(dmy[0]), int(dmy[1]));
    int day = date.getDayOfWeek().getValue() - 1;

    // Time -> minutes since midnight
    String[] hms = split(timeStr.trim(), ':');
    float minutes = int(hms[0]) * 60 + int(hms[1]) + int(hms[2]) / 60.0;

    plays.add(new Play(day, minutes, title));
  }
  println("Plays created: " + plays.size());
}

void draw() {
  background(230, 40, 10);

  float cx = width / 2.0;
  float cy = height / 2.0;

  // advance the sweeping hand
  if (sweep < 1440) sweep += sweepSpeed;

  drawClockFace(cx, cy);

  // dots (only those the hand has passed)
  hovered = null;
  for (Play p : plays) {
    if (p.minutes <= sweep) {
      if (p.isHovered(mouseX - cx, mouseY - cy)) hovered = p;
    }
  }
  for (Play p : plays) {
    if (p.minutes <= sweep) p.display(cx, cy);
  }

  drawHand(cx, cy);
  drawInfo();
}

void drawClockFace(float cx, float cy) {
  // rings
  noFill();
  stroke(0, 0, 100, 20);
  strokeWeight(1);
  for (int d = 0; d < 7; d++) {
    float r = ringRadius(d);
    ellipse(cx, cy, r * 2, r * 2);
  }

  // hour ticks and labels
  for (int h = 0; h < 24; h++) {
    float a = map(h, 0, 24, 0, TWO_PI) - HALF_PI;
    float x1 = cx + cos(a) * (ringRadius(0) - 12);
    float y1 = cy + sin(a) * (ringRadius(0) - 12);
    float x2 = cx + cos(a) * (ringRadius(6) + 12);
    float y2 = cy + sin(a) * (ringRadius(6) + 12);
    stroke(0, 0, 100, h % 6 == 0 ? 35 : 10);
    line(x1, y1, x2, y2);
  }
  fill(0, 0, 100, 80);
  noStroke();
  textSize(16);
  float labelR = ringRadius(6) + 32;
  for (int h = 0; h < 24; h += 6) {
    float a = map(h, 0, 24, 0, TWO_PI) - HALF_PI;
    text(nf(h, 2) + ":00", cx + cos(a) * labelR, cy + sin(a) * labelR);
  }

  // day labels, just to the right of midnight on each ring
  textSize(11);
  fill(0, 0, 100, 60);
  for (int d = 0; d < 7; d++) {
    text(dayNames[d], cx + 18, cy - ringRadius(d));
  }
}

void drawHand(float cx, float cy) {
  float a = map(sweep, 0, 1440, 0, TWO_PI) - HALF_PI;
  stroke(0, 0, 100, 70);
  strokeWeight(2);
  line(cx, cy, cx + cos(a) * (ringRadius(6) + 12), cy + sin(a) * (ringRadius(6) + 12));
  noStroke();
  fill(0, 0, 100);
  ellipse(cx, cy, 8, 8);
}

void drawInfo() {
  fill(0, 0, 100, 90);
  noStroke();
  textSize(22);
  text("When do I listen to music?", width / 2, 30);
  textSize(12);
  text(plays.size() + " plays  |  click to replay", width / 2, height - 20);

  if (hovered != null) {
    String t = hovered.title + "  (" + dayNames[hovered.day] + " " + hovered.timeString() + ")";
    textSize(14);
    float w = textWidth(t) + 20;
    fill(0, 0, 0, 80);
    rect(width / 2 - w / 2, height - 62, w, 26, 6);
    fill(0, 0, 100);
    text(t, width / 2, height - 49);
  }
}

void mousePressed() {
  sweep = 0;   // replay the animation
}

float ringRadius(int day) {
  return 110 + day * 42;
}

// ---------------------------------------------------------------
class Play {
  int day;          // 0 = Monday ... 6 = Sunday
  float minutes;    // minutes since midnight
  String title;
  float x, y;       // position relative to the clock centre
  float hue;
  float size;

  Play(int day, float minutes, String title) {
    this.day = day;
    this.minutes = minutes;
    this.title = title;

    float angle = map(minutes, 0, 1440, 0, TWO_PI) - HALF_PI;
    float r = ringRadius(day) + random(-9, 9);   // small jitter so overlapping plays stay visible
    x = cos(angle) * r;
    y = sin(angle) * r;

    hue = map(minutes, 0, 1440, 200, 560) % 360; // colour shifts through the day
    size = random(7, 11);
  }

  void display(float cx, float cy) {
    noStroke();
    fill(hue, 80, 100, 75);
    ellipse(cx + x, cy + y, size, size);
    if (this == hovered) {
      noFill();
      stroke(0, 0, 100);
      strokeWeight(2);
      ellipse(cx + x, cy + y, size + 8, size + 8);
    }
  }

  boolean isHovered(float mx, float my) {
    return dist(mx, my, x, y) < size / 2 + 4;
  }

  String timeString() {
    int h = int(minutes / 60);
    int m = int(minutes % 60);
    return nf(h, 2) + ":" + nf(m, 2);
  }
}
