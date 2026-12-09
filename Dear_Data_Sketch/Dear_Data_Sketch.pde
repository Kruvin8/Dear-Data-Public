// Dear Data Solar System

Table table;        // table means reference from the csv file
DayPlanet[] planets; // array that will hold data of each day

void setup() {
  size(1400, 800); 
  

  table = loadTable("Dear data.csv", "header");  // the CSV file 
  

  planets = new DayPlanet[100]; // 100 planets to show 100 pieces of data and it is assigned to planets 
  
  for (int i = 0; i < 100; i++) { // remember we always start from 0
    TableRow row = table.getRow(i);
    

    String date = row.getString(0); 
    int secTime = toMinutes(row.getString(1));
    int secNotif = row.getInt(2);
    int unlocks = row.getInt(3);
    int genTime = toMinutes(row.getString(5));
    int genNotif = row.getInt(6);
    
   
    float x = (i % 10) * 140 +70; // sub in values
    float y = (i / 10) * 80 +40; // division of decimal always choses the first value.
    

    planets[i] = new DayPlanet(x, y, date, genTime, secTime, secNotif, unlocks, genNotif); // array to store the values for each specific date
  }
}

void draw() {
  println(mouseX,mouseY);
  background(15, 18, 35); 
  frameRate(10); // frame rate of the stars to make sure they dont flicker too fast
  

  for (int i = 0; i < planets.length; i++) { // draw each planet on the canvas
    planets[i].display();
  }
  
  for (int i = 0; i < planets.length; i++) { // check whenever the mouse hovers a planet
    planets[i].checkHover();
  }
}

int toMinutes(String text) {
  text = text.replace("m", "").trim(); // Remove "m" and any extra spaces
    return int(text); // Just minutes (like "45")
  }


  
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
      

      blueSize = min(genTime / 7.0, 60); // 60 means the size of the planet will be capped there
      pinkSize = min(secTime / 7.0, 60);
      

      biggestSize = max(blueSize, pinkSize);
      if (biggestSize == 0){
        biggestSize = 8; // since our grey circle is 8
  }
  }
  
// function for how to display the planets
  void display() {

    fill(255, 120);
    noStroke();
    for (int s = 0; s < genNotif / 10; s++) { // assign random position to each notif star
      ellipse(x + random(-62, 62), y + random(-34, 34), 2, 2);
    }
    
    // deciding what colour planets are
    if (blueSize == 0 && pinkSize == 0) {
      fill(80, 90, 110); 
      ellipse(x, y, 7, 7);
    } else if (blueSize >= pinkSize) {
      fill(70, 170, 230); 
      ellipse(x, y, blueSize, blueSize);
      fill(255, 70, 110); 
      ellipse(x, y, pinkSize, pinkSize);
    } else {
      fill(255, 70, 110); 
      ellipse(x, y, pinkSize, pinkSize);
      fill(70, 170, 230); 
      ellipse(x, y, blueSize, blueSize);
    }
    
    // apply a golden ring if I unlocked my phone over 50 times
    if (phoneUnlocks > 50) {
      noFill();
      stroke(255, 215, 0);
      strokeWeight(2);
      ellipse(x, y, biggestSize + 11, biggestSize + 5);
    }
    
    // show yellow moons in a neat row below the planet (1 moon per secure notification)
    fill(255, 255, 100);
    noStroke();
    for (int m = 0; m < secNotif; m++) {  // similar to what we done in the notif stars same concept.
      ellipse(x - 14 + (m * 7.5), y + 33, 4.5, 4.5);
    }
  }
  

  void checkHover() {
    if (dist(mouseX, mouseY, x, y) < 32) {
      noFill();
      stroke(255); // white ring 
      strokeWeight(2);
      ellipse(x, y, biggestSize + 15, biggestSize + 15);
      
      float boxX = min(mouseX + 15, width - 205); // starting co ordinates
      float boxY = min(mouseY + 15, height - 120);
      

      fill(25, 30, 55, 240);
      stroke(100, 200, 255);
      rect(boxX, boxY, 195, 110, 15); // last number means how round our box is 
      

      textSize(13);
      textAlign(LEFT, TOP);
      
      fill(255);
      text("Date: " + date, boxX + 10, boxY + 10);
      
      fill(120, 200, 255);
      text("General: " + genTime + "m (" + genNotif + " notifs)", boxX + 10, boxY + 32);
      
      fill(255, 110, 140);
      text("Secure: " + secTime + "m (" + secNotif + " notifs)", boxX + 10, boxY + 54);
      
      fill(255, 220, 100);
      text("Unlocks: " + phoneUnlocks, boxX  + 10, boxY + 76);
    }
  }
}
