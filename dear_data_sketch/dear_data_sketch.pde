String CSV_FILE = "data.csv";
int MAX_ITEMS = 100;

ArrayList<DataItem> items = new ArrayList<DataItem>();
ArrayList<DataItem> drawOrder;   // same objects, biggest first, so small circles stay visible on top
float minVal, maxVal;
float margin = 50;
float baseline;

void setup() {
  size(1400, 600);
  baseline = height / 2;
  textFont(createFont("Arial", 14));
  noStroke();   // no outlines on anything, so this only needs to be set once

  Table table = loadTable(CSV_FILE, "header");
  int n = min(table.getRowCount(), MAX_ITEMS);

  // find min and max spend so values can be scaled to 0..1
  minVal = Float.MAX_VALUE;
  maxVal = -Float.MAX_VALUE;
  for (int i = 0; i < n; i++) {
    float v = table.getRow(i).getFloat("spent");
    minVal = min(minVal, v);
    maxVal = max(maxVal, v);
  }

  // one DataItem object per transaction, spaced evenly along one line
  float spacing = (width - 2 * margin) / n;
  for (int i = 0; i < n; i++) {
    TableRow row = table.getRow(i);
    float v = row.getFloat("spent");
    String colourName = row.getString("colour");
    if (colourName == null) colourName = "";

    // sqrt() stops a few big purchases (e.g. 48.12) from making all the others tiny
    float norm = sqrt(map(v, minVal, maxVal, 0, 1));

    float x = margin + spacing * (i + 0.5);
    items.add(new DataItem(x, baseline, norm, colourName, spacing));
  }

  // draw order: largest circles first so small ones are never hidden behind them
  drawOrder = new ArrayList<DataItem>(items);
  for (int a = 0; a < drawOrder.size(); a++) {
    for (int b = a + 1; b < drawOrder.size(); b++) {
      if (drawOrder.get(b).diameter > drawOrder.get(a).diameter) {
        DataItem tmp = drawOrder.get(a);
        drawOrder.set(a, drawOrder.get(b));
        drawOrder.set(b, tmp);
      }
    }
  }
}

void draw() {
  background(255);

  for (DataItem d : items) d.update();
  for (DataItem d : drawOrder) d.display();

  drawLegend();
}

void drawLegend() {
  float ly = height - 62;
  fill(colourFor("green"));  ellipse(30, ly, 14, 14);
  fill(colourFor("yellow")); ellipse(150, ly, 14, 14);
  fill(colourFor("red"));    ellipse(280, ly, 14, 14);

  fill(30);
  textAlign(LEFT, CENTER);
  textSize(13);
  text("Green: £1 - £5", 42, ly);
  text("Yellow: £6 - £15", 162, ly);
  text("Red: £15+", 292, ly);

  textAlign(LEFT, BASELINE);
  text("Each circle = one purchase, transaction 1 to 100 from left to right.", 20, height - 32);
  text("Bigger circle and stronger vibration = more money spent  (smallest £" + nf(minVal, 0, 2) + ", largest £" + nf(maxVal, 0, 2) + ")", 20, height - 14);
}

// turns the colour word from the spreadsheet into a colour
color colourFor(String c) {
  c = c.trim().toLowerCase();
  if (c.equals("green"))  return color(12, 87, 0);
  if (c.equals("yellow")) return color(163, 163, 38);
  return color(94, 0, 17);   // red
}

class DataItem {
  float x, y, baseY;
  float diameter;    // size encodes value
  float amp;         // vibration distance encodes value
  float speed;       // vibration speed encodes value
  float phase;       // random offset so circles don't move in sync
  color col;         // one of the 3 fixed colours

  DataItem(float x, float y, float norm, String colourName, float spacing) {
    this.x = x;
    this.y = y;
    this.baseY = y;

    diameter = map(norm, 0, 1, spacing * 0.35, spacing * 2.2);
    amp      = map(norm, 0, 1, 1, 75);      // gentle bounce: at most 25 px
    speed    = map(norm, 0, 1, 0.02, 0.15);
    phase    = random(TWO_PI);

    col = colourFor(colourName);
  }

  void update() {
    y = baseY + (noise(frameCount * speed + phase)-0.5) * amp;
  }

  void display() {
    fill(col, 190);          // slightly see-through so overlaps show
    ellipse(x, y, diameter, diameter);
  }
}
