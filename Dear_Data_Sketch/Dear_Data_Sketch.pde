// --- MY DEAR DATA SOLAR SYSTEM ---
// Reads 100 days of phone usage from "Dear data.csv" and draws each day as a planet

Table table;         // Holds the spreadsheet data
DayPlanet[] planets; // List of our 100 DayPlanet objects

void setup() {
  size(1400, 800); // Widescreen canvas so all 100 planets fit cleanly on screen
  
  // Load the CSV file from the sketch's "data" folder
  table = loadTable("Dear data.csv", "header");
  
  // Make space for 100 planets (10x10 grid)
  planets = new DayPlanet[100];
  
  for (int i = 0; i < 100; i++) {
    // Get row 'i + 1' (skips row 0 which is the "DEAR DATA PROJECT" title row)
    TableRow row = table.getRow(i + 1);
    
    // Read each column from the spreadsheet (A=0, B=1, C=2, D=3, F=5, G=6)
    String date = row.getString(0);
    int secTime = toMinutes(row.getString(1));
    int secNotif = row.getInt(2);
    int unlocks = row.getInt(3);
    int genTime = toMinutes(row.getString(5));
    int genNotif = row.getInt(6);
    
    // Calculate X and Y position in a 10x10 grid across 1400x800
    float x = (i % 10) * 140 + 70;
    float y = (i / 10) * 80 + 40;
    
    // Create the DayPlanet object for this day
    planets[i] = new DayPlanet(x, y, date, genTime, secTime, secNotif, unlocks, genNotif);
  }
}

void draw() {
  background(15, 18, 35); // Dark space background
  randomSeed(1);          // Keeps the background stars still instead of flickering
  
  // First loop: draw all 100 planets
  for (int i = 0; i < planets.length; i++) {
    planets[i].display();
  }
  
  // Second loop: check for mouse hover (done second so the popup box always sits on top)
  for (int i = 0; i < planets.length; i++) {
    planets[i].checkHover();
  }
}

// Helper function to turn text like "2h05m" or "45m" into total minutes
int toMinutes(String text) {
  text = text.replace("m", "").trim(); // Remove "m" and any extra spaces
  
  if (text.contains("h")) {
    String[] parts = split(text, "h"); // Split into hours and minutes
    int hours = int(parts[0].trim());
    int mins = 0;
    if (parts.length > 1 && parts[1].trim().length() > 0) {
      mins = int(parts[1].trim());
    }
    return hours * 60 + mins;
  } else {
    return int(text); // Just minutes (like "45")
  }
}

// --- DAYPLANET CLASS ---
// Blueprint for a single day's planet
class DayPlanet {
  float x, y;
  String date;
  int genTime, secTime, secNotif, phoneUnlocks, genNotif;
  float blueSize, pinkSize, biggestSize;
  
  // Constructor: saves all the stats for one day
  DayPlanet(float tempX, float tempY, String tempDate, int tempGen, int tempSec, int tempSecN, int tempUnlocks, int tempGenN) {
    x = tempX;
    y = tempY;
    date = tempDate;
    genTime = tempGen;
    secTime = tempSec;
    secNotif = tempSecN;
    phoneUnlocks = tempUnlocks;
    genNotif = tempGenN;
    
    // Divide minutes by 7 to get pixel size, and cap it at 56px so it fits inside the 80px row height
    blueSize = min(genTime / 7.0, 56);
    pinkSize = min(secTime / 7.0, 56);
    
    // Find which circle is bigger (or use 8 if both are 0)
    biggestSize = max(blueSize, pinkSize);
    if (biggestSize == 0) biggestSize = 8;
  }
  
  // Draws the planet and all its features
  void display() {
    // 1. Background stars (1 star for every 10 general notifications)
    fill(255, 120);
    noStroke();
    for (int s = 0; s < genNotif / 10; s++) {
      ellipse(x + random(-62, 62), y + random(-34, 34), 2, 2);
    }
    
    // 2. Main circles (draw whichever circle is bigger FIRST so the smaller one sits on top)
    if (blueSize == 0 && pinkSize == 0) {
      fill(80, 90, 110); // Tiny grey dot if 0 screen time all day
      ellipse(x, y, 7, 7);
    } else if (blueSize >= pinkSize) {
      fill(70, 170, 230); // Blue on bottom (General screen time)
      ellipse(x, y, blueSize, blueSize);
      fill(255, 70, 110); // Pink on top (Secure screen time)
      ellipse(x, y, pinkSize, pinkSize);
    } else {
      fill(255, 70, 110); // Pink on bottom (Secure screen time)
      ellipse(x, y, pinkSize, pinkSize);
      fill(70, 170, 230); // Blue on top (General screen time)
      ellipse(x, y, blueSize, blueSize);
    }
    
    // 3. Gold ring if I unlocked my phone over 50 times
    if (phoneUnlocks > 50) {
      noFill();
      stroke(255, 215, 0);
      strokeWeight(2);
      ellipse(x, y, biggestSize + 11, biggestSize + 5);
    }
    
    // 4. Yellow moons in a neat row below the planet (1 moon per secure notification)
    fill(255, 255, 100);
    noStroke();
    for (int m = 0; m < secNotif; m++) {
      ellipse(x - 14 + (m * 5.5), y + 33, 3.5, 3.5);
    }
  }
  
  // Shows a popup card with that day's exact numbers when you hover over a planet
  void checkHover() {
    if (dist(mouseX, mouseY, x, y) < 32) {
      // White selection ring around the planet
      noFill();
      stroke(255);
      strokeWeight(2);
      ellipse(x, y, biggestSize + 15, biggestSize + 15);
      
      // Keep the popup box inside the window edges
      float boxX = min(mouseX + 15, width - 205);
      float boxY = min(mouseY + 15, height - 120);
      
      // Popup card background
      fill(25, 30, 55, 240);
      stroke(100, 200, 255);
      rect(boxX, boxY, 195, 110, 8);
      
      // Stats text inside the popup card
      textSize(13);
      textAlign(LEFT, TOP);
      
      fill(255);
      text("Date: " + date, boxX + 10, boxY + 10);
      
      fill(120, 200, 255);
      text("General: " + genTime + "m (" + genNotif + " notifs)", boxX + 10, boxY + 32);
      
      fill(255, 110, 140);
      text("Secure: " + secTime + "m (" + secNotif + " notifs)", boxX + 10, boxY + 54);
      
      fill(255, 220, 100);
      text("Unlocks: " + phoneUnlocks, boxX + 10, boxY + 76);
    }
  }
}
