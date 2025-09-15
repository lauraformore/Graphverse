
import pathfinder.*;
import java.util.Collections;
import java.util.ArrayList;


import ddf.minim.*;
import ddf.minim.analysis.*;
import ddf.minim.effects.*;
import ddf.minim.signals.*;
import ddf.minim.spi.*;
import ddf.minim.ugens.*;
import gifAnimation.*;



ArrayList<Integer> secuencia = new ArrayList<Integer>();
boolean procesado = false;
boolean noExiste = false;
ArrayList<Integer> vectorNulo = new ArrayList<Integer>();
Grafo grafo;


int pantalla = 0;
Gif estrellas;
PImage fondo_1, fondo_2, titulo, sonido_encendido, sonido_apagado, boton, volver;
PFont letra;
Minim minim;
AudioPlayer sound;
float backX, backY, backWidth, backHeight; 
String input = ""; 
String savedValue = ""; 


boolean focused = false ; 

void setup() {
  letra = createFont("PixelSplitter-Bold.ttf", 20);
  minim = new Minim(this);
  titulo = loadImage("titulo.png");
  fondo_1 = loadImage("image.png");
  fondo_2 = loadImage("Fondo_2.jpeg");
  estrellas = new Gif(this, "Sobre.gif");
  boton = loadImage("boton.png");
  volver = loadImage("volver.png");
  sound = minim.loadFile("fondo.mp3");
  sound.loop();

  
  
  
  volver.resize(volver.width/8, volver.height/8); 
  
  size(800, 700);
  
  backX = width * 0.89;
  backY = height * 0.02;
  backWidth = volver.width;
  backHeight = volver.height;
}

void draw() {
  
  switch(pantalla) {
    case 0: inicio(); break;
    case 1: procedimiento(); break;
  }
}

void inicio() {
  image(fondo_1, 0, 0, width, height);
  
   
  imageMode(CENTER);
  titulo.resize(870, 800);
  image(titulo, width/2, height/2 - 100);
  imageMode(CORNER);
  
  tint(255, 255 * 0.15);
  image(estrellas, 0, 0);
  estrellas.loop();
  
  
  boton(width*0.25, height*0.48, width*0.5, height*0.3, pantalla == 0);
  
}

void procedimiento() {
  image(fondo_2, 0, 0, width, height);
  
  fill(255);
  noStroke();
  ellipse(backX + backWidth/2, backY + backHeight/2, backWidth + 10, backHeight + 10);
  
  if (mouseOverVolver()) tint(100);
  image(volver, backX, backY);
  noTint();
  
 
  fill(255);
  stroke(0);
  rect( width *0.23 , height*0.07, 400, 100);
  
  fill(0);
  textSize(40);
  textAlign(LEFT, CENTER);
  text(input,  width *0.23 + 10, height*0.07 + 100 / 2);
  
  if(procesado){
    fill(255);
    text("Secuencia: " + secuencia.toString(), 50, 200);
    text(noExiste ? "NO existe" : "Si existe", 50, 250);   
    if (!noExiste) {
      grafo.dibujar();
    }
  }
  
}

void mousePressed() {
  if (pantalla == 0 && mouseOverBotonPlay()) {
    pantalla = 1;
  } else if (pantalla == 1 && mouseOverVolver()) {
    pantalla = 0;
  }
  else if (pantalla == 1) {
    
    if (mouseX > width*0.23 && mouseX <  width*0.23 + 400 && mouseY > height*0.07 && mouseY < height*0.07 + 100) {
      focused = true;
    } else {
      focused = false;
    }
    
  }
  
}

 
void keyPressed() {
  if (focused) {
    if (key >= '0' && key <= '9') { 
      input += key;
    } else if (key == BACKSPACE && input.length() > 0) { 
      input = input.substring(0, input.length() - 1);
    } else if (key == RETURN || key == ENTER) { 
      if (!input.isEmpty()) {
        secuencia.clear();
        for (char c : input.toCharArray()) {
          secuencia.add(Character.getNumericValue(c));
        }
      //vectorNulo = new ArrayList<Integer>(Collections.nCopies(secuencia.size(), 0)); // Crear vector nulo para comparar despues 
      procesar();
      input = ""; 
    }
    }
  }
}


void procesar() {
  ArrayList<Integer> vector = new ArrayList<>(secuencia);
   ordenar(vector);
   noExiste = !procedimiento(vector); 
   procesado = true;
    if (!noExiste) {
      construirGrafo(secuencia); 
    }
}

void ordenar(ArrayList<Integer> vector) {
  Collections.sort(vector, Collections.reverseOrder()); 
}


boolean procedimiento(ArrayList<Integer> vector) {
  
 while (!vector.isEmpty()) {
    if (vector.stream().anyMatch(x -> x < 0)) return false;
    if (vector.stream().allMatch(x -> x == 0)) return true;
    if (vector.stream().mapToInt(Integer::intValue).sum() % 2 != 0) return false;
    eliminar(vector);
  }
  return false;
}


void eliminar(ArrayList<Integer> vector) {
  if (vector.isEmpty()) return;

  int limite = Math.min(vector.get(0), vector.size() );
  for (int i = 1; i <= limite; i++) {
    vector.set(i, vector.get(i) - 1);
  }

  vector.remove(0);
  ordenar(vector);
  escribir(vector);
}

void escribir(ArrayList<Integer> vector) {
  println(vector);
}


boolean mouseOverBotonPlay() {
  return mouseX >= width*0.35 && mouseX <= width*0.65 && 
         mouseY >= height*0.48 && mouseY <= height*0.78;
}

boolean mouseOverVolver() {
  return mouseX >= backX && mouseX <= backX + backWidth && 
         mouseY >= backY && mouseY <= backY + backHeight;
}

void boton(float x, float y, float w, float h, boolean activo) {
  if (activo && mouseX > x && mouseX < x + w && mouseY > y && mouseY < y + h) {
    tint(100);
  } else {
    noTint();
  }
  image(boton, x, y, w, h);
  noTint();
  
  textAlign(CENTER, CENTER);
  textFont(letra);
  fill(0);
}



void construirGrafo(ArrayList<Integer> secuencia) {
  grafo = new Grafo();
  ArrayList<Integer> tempSec = new ArrayList<>(secuencia);
  ArrayList<Nodo> nodos = new ArrayList<>();

  for (int i = 0; i < tempSec.size(); i++) {
    float angle = map(i, 0, tempSec.size(), 0, TWO_PI);
    float x = width / 2 + cos(angle) * 200;
    float y = height / 2 + sin(angle) * 200  +100;
    nodos.add(new Nodo(x, y, i));
    grafo.agregarNodo(nodos.get(i));
  }

  for (int i = 0; i < tempSec.size(); i++) {
    for (int j = i + 1; j < tempSec.size(); j++) {
      if (tempSec.get(i) > 0 && tempSec.get(j) > 0) {
        grafo.agregarArista(nodos.get(i), nodos.get(j));
        tempSec.set(i, tempSec.get(i) - 1);
        tempSec.set(j, tempSec.get(j) - 1);
      }
    }
  }
}


class Grafo {
  ArrayList<Nodo> nodos;
  ArrayList<Arista> aristas;

  Grafo() {
    nodos = new ArrayList<>();
    aristas = new ArrayList<>();
  }

  void agregarNodo(Nodo n) {
    nodos.add(n);
  }

  void agregarArista(Nodo a, Nodo b) {
    aristas.add(new Arista(a, b));
  }

  void dibujar() {
    for (Arista a : aristas) {
      a.dibujar();
    }
    for (Nodo n : nodos) {
      n.dibujar();
    }
  }
}


class Nodo {
  float x, y;
  int id;

  Nodo(float x, float y, int id) {
    this.x = x;
    this.y = y;
    this.id = id;
  }

  void dibujar() {
    fill(#5e17eb);
    ellipse(x, y, 50, 50);
    fill(255);
    textAlign(CENTER, CENTER);
    text(id, x, y);
  }
}

class Arista {
  Nodo a, b;

  Arista(Nodo a, Nodo b) {
    this.a = a;
    this.b = b;
  }
  
void dibujar() {
    stroke(255);
    strokeWeight(2);
    line(a.x, a.y, b.x, b.y);
  }
}
