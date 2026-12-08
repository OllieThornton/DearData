String[] categories;
ArrayList<String> days, causes;
ArrayList<Entry> entries;
float axisLowerX, axisUpperX, axisLowerY, axisUpperY, axisWidth, axisHeight;
color[] causeColours;

void setup() {
  initialiseVariables();

  readData();
  
  generateColours();

  size(750, 750);
}

void draw() {
  background(200);
  if (!keyPressed) { // Only draws the legend when a key is pressed
    drawLegendText();
    
    drawAxis();
  
    drawAxisText();
    
    drawEntries();
  } else {
    drawLegend();
  }
}

void initialiseVariables() {
  days = new ArrayList<String>();
  causes = new ArrayList<String>();
  entries = new ArrayList<Entry>();
  
  days.add("Monday");
  days.add("Tuesday");
  days.add("Wednesday");
  days.add("Thursday");
  days.add("Friday");
  days.add("Saturday");
  days.add("Sunday"); // Adds each possible day in order
}

void readData() {
  String[] lines = loadStrings("Data.csv");
  for (int i = 0; i < lines.length; i++) {
    if (i == 0) {
      categories = lines[i].split(","); // Gets data headers
    } else {
      String[] values = lines[i].split(",");
      String day = values[0].strip();
      String cause = values[1].strip();
      int numOfLogicErrors = Integer.parseInt(values[2].strip());
      int numOfSyntaxErrors = Integer.parseInt(values[3].strip()); // Splits line into separate data pieces

      if (!causes.contains(cause)) {
        causes.add(cause); // Only adds the cause to the list if it hasn't been previously added
      }

      entries.add(new Entry(day, cause, numOfLogicErrors, numOfSyntaxErrors)); // Creates a new instance of the Entry class and adds it to a list
    }
  } 
}

void generateColours() { // Generates random colours for each cause
  causeColours = new color[causes.size()];
  for(int i = 0; i < causeColours.length; i++) {
    causeColours[i] = color(random(255), random(255), random(255));
  }
}

void drawAxis() { // Draws the axis for the diagram
  stroke(0);
  axisLowerX = width*(1.0/12);
  axisUpperX = width*(11.0/12);
  axisLowerY = height*(1.0/12);
  axisUpperY = height*(11.0/12);
  axisWidth = axisUpperX - axisLowerX;
  axisHeight = axisUpperY - axisLowerY;
  line(axisLowerX, axisUpperY, axisUpperX, axisUpperY);
  line(axisLowerX, axisUpperY, axisLowerX, axisLowerY);
}

void drawAxisText() { // Draws the text for each section of the axis
  fill(0);
  int numOfSections = days.size();

  textAlign(CENTER, TOP);
  textSize(width/40);

  for (int i = 0; i < numOfSections; i++) {
    float xPos = (((i*(1.0/7))+(1.0/14)) * axisWidth) + axisLowerX;
    text(days.get(i), xPos, axisUpperY + 5);
  }
}

void drawEntries() { // Iterates through all the entries to draw them
  int[] numOfDays = new int[7];
  int[] entryProgress = new int[7];
  
  for (int i = 0; i < 7; i++) {
    numOfDays[i] = 0;
    entryProgress[i] = 0;
  }
  
  for (Entry entry : entries) {
    numOfDays[days.indexOf(entry.day)] += 1;
  }
  
  for (Entry entry : entries) {
    drawEntry(entry, 15, (((days.indexOf(entry.day)*(1.0/7))+(1.0/14)) * axisWidth) + axisLowerX,(entryProgress[days.indexOf(entry.day)]*(1.0/(numOfDays[days.indexOf(entry.day)] - 1)) * (axisHeight - 15)) + ((1 + (0.2 * (400 / height))) * axisLowerY));
    entryProgress[days.indexOf(entry.day)] += 1;
  }
}

void drawEntry(Entry entry, int size, float x, float y) { // Draws each entry
  ellipseMode(CENTER);
  String day = entry.day;
  String cause = entry.cause;
  int numOfLogicErrors = entry.numOfLogicErrors;
  int numOfSyntaxErrors = entry.numOfSyntaxErrors;
  
  int causeIndex = causes.indexOf(cause);
  color colour = causeColours[causeIndex];
  
  fill(colour);
  circle(x, y, size);
  
  drawLogicErrors(numOfLogicErrors, size, x, y);
  drawSyntaxErrors(numOfSyntaxErrors, size, x, y);
}

void drawLogicErrors(int numOfErrors, int entrySize, float entryX, float entryY) {
  noStroke(); // Draws all the logic errors in a semi circle around the entry
  float degreesApart = PI / numOfErrors / 3;
  for (int i = 0; i < numOfErrors; i++) {
    float x = cos(degreesApart * i * 3);
    float y = sin(degreesApart * i * 3);
    x = entryX + x * entrySize * 1.5;
    y = entryY + y * entrySize * 1.5;
    PVector corner1 = new PVector(x, y);
    
    x = cos((degreesApart * i - 0.1) * 3);
    y = sin((degreesApart * i - 0.1) * 3);
    x = entryX + x * entrySize * 1.1;
    y = entryY + y * entrySize * 1.1;
    PVector corner2 = new PVector(x, y);
    
    x = cos((degreesApart * i + 0.1) * 3);
    y = sin((degreesApart * i + 0.1) * 3);
    x = entryX + x * entrySize * 1.1;
    y = entryY + y * entrySize * 1.1;
    PVector corner3 = new PVector(x, y);
    
    fill(255, 255, 0);
    triangle(corner1.x, corner1.y, corner2.x, corner2.y, corner3.x, corner3.y);
  }
  stroke(1);
}

void drawSyntaxErrors(int numOfErrors, int entrySize, float entryX, float entryY) {
  noStroke(); // Draws all the syntax errors in a semi circle around the entry
  float degreesApart = PI / numOfErrors / 3;
  for (int i = 0; i < numOfErrors; i++) {
    float x = cos(PI + degreesApart * i * 3);
    float y = sin(PI + degreesApart * i * 3);
    x = entryX + x * entrySize * 1.5;
    y = entryY + y * entrySize * 1.5;
    
    fill(255, 0, 0);
    circle(x, y, entrySize * 0.5);
  }
}

void drawLegendText() { // Draws text for how to show the legend
  fill(0);
  textAlign(LEFT, TOP);
  text("Press any key for the legend", 0, 0);
}

void drawLegend() { // Draws the legend
  drawEntry(new Entry("Monday", "Dear Data", 3, 3), 50, width / 2, height / 2); 
  fill(0); // Draws an example entry
  textAlign(LEFT, TOP);
  text("The colour of the circle is the cause for programming", 0, 0);
  for (int i = 0; i<causes.size(); i++) { // Shows what the different cause colours represent
    fill(causeColours[i]);
    circle(20, 20*(i+1.5), 15);
    textAlign(LEFT);
    fill(0);
    text("- " + causes.get(i), 30, 20*(i+1.75));
  }
  
  text("The number of yellow triangles are the number of logic errors", 10, 120); // Defines the symbols for the errors
  text("The number of red circles are the number of syntax errors", 10, 140);
}
