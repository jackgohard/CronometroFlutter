import 'package:flutter/material.dart';
import 'dart:async';

// Funzione main: punto di partenza dell'applicazione
void main() {
  runApp(const ChronoApp());
}

// Widget principale dell'app (StatelessWidget perché non cambia)
class ChronoApp extends StatelessWidget {
  const ChronoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cronometro',
      // Tema moderno con colori personalizzati
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        scaffoldBackgroundColor: Colors.grey[50],
        useMaterial3: true, // Design Material 3 (più moderno)
      ),
      home: const ChronoScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// Schermata principale del cronometro (StatefulWidget perché ha uno stato che cambia)
class ChronoScreen extends StatefulWidget {
  const ChronoScreen({super.key});

  @override
  State<ChronoScreen> createState() => _ChronoScreenState();
}

class _ChronoScreenState extends State<ChronoScreen> {
  // Variabili di stato del cronometro
  int totalSeconds = 0; // Conta i decimi di secondo (es: 10 = 1 secondo)
  bool paused = false; // true = cronometro in pausa
  String buttonState = 'START'; // Può essere: START, STOP o RESET

  // PRIMO STREAM: genera tick ogni 100ms
  StreamSubscription<int>? tickSubscription;
  
  // SECONDO STREAM: riceve i secondi e aggiorna l'interfaccia
  StreamController<int>? secStreamController;
  StreamSubscription<int>? secSubscription;

  @override
  void initState() {
    super.initState();
    // Inizializziamo il controller per il secondo stream
    secStreamController = StreamController<int>();
    
    // IMPORTANTE: ascoltiamo il secStream per aggiornare l'interfaccia
    secSubscription = secStreamController!.stream.listen((seconds) {
      // Questo viene chiamato ogni secondo
      setState(() {
        // L'interfaccia si aggiorna automaticamente
      });
    });
  }

  // Metodo che avvia il conteggio del cronometro
  void startCounting() {
    // PRIMO STREAM: genera un tick ogni 100 millisecondi
    Stream<int> tickStream = Stream.periodic(
      const Duration(milliseconds: 100),
      (count) => count,
    );

    int tickCount = 0;
    
    // Ascoltiamo ogni tick del primo stream
    tickSubscription = tickStream.listen((tick) {
      // Se è in pausa, non facciamo nulla
      if (paused) return;

      // Incrementiamo i decimi di secondo
      totalSeconds++;
      tickCount++;
      
      // PIPELINE: ogni 10 tick (= 1 secondo) passiamo il valore al secondo stream
      if (tickCount == 10) {
        // Inviamo i secondi al SECONDO STREAM
        secStreamController?.add(totalSeconds ~/ 10);
        tickCount = 0;
      }
      
      // Aggiorniamo anche ad ogni tick per vedere i decimi
      setState(() {});
    });
  }

  // Gestisce il pulsante principale (START/STOP/RESET)
  void onMainButtonPress() {
    setState(() {
      if (buttonState == 'START') {
        // Avvia il cronometro
        buttonState = 'STOP';
        totalSeconds = 0;
        paused = false;
        startCounting();
      } else if (buttonState == 'STOP') {
        // Ferma il cronometro
        buttonState = 'RESET';
        tickSubscription?.cancel();
      } else {
        // Resetta tutto
        buttonState = 'START';
        totalSeconds = 0;
        paused = false;
      }
    });
  }

  // Gestisce il pulsante pausa/resume
  void onPauseButtonPress() {
    // Il pulsante pausa funziona solo quando il cronometro è attivo
    if (buttonState != 'STOP') return;

    setState(() {
      paused = !paused; // Inverte lo stato di pausa
    });
  }

  // Formatta il tempo in formato MM:SS.d (minuti:secondi.decimi)
  String getTimeText() {
    int min = totalSeconds ~/ 600; // ~/ è la divisione intera
    int sec = (totalSeconds ~/ 10) % 60; // % è il resto (modulo)
    int tenth = totalSeconds % 10;
    
    // padLeft aggiunge zeri a sinistra se necessario (es: 5 → 05)
    return '${min.toString().padLeft(2, '0')}:'
           '${sec.toString().padLeft(2, '0')}.'
           '$tenth';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Gradiente di sfondo per un look più moderno
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.deepPurple.shade50,
              Colors.blue.shade50,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Titolo dell'app
                Text(
                  'CRONOMETRO',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 4,
                    color: Colors.deepPurple.shade300,
                  ),
                ),
                const SizedBox(height: 60),
                
                // Display del tempo con design più pulito
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 30,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepPurple.withOpacity(0.1),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Text(
                    getTimeText(),
                    style: TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.w200,
                      letterSpacing: 2,
                      color: Colors.deepPurple.shade700,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // Indicatore di stato
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getStatusText(),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                
                const SizedBox(height: 80),
                
                // Pulsanti di controllo
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Pulsante Pausa/Resume
                    _buildControlButton(
                      icon: paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                      color: Colors.orange,
                      onPressed: onPauseButtonPress,
                      isEnabled: buttonState == 'STOP',
                    ),
                    
                    const SizedBox(width: 30),
                    
                    // Pulsante principale (Start/Stop/Reset)
                    _buildControlButton(
                      icon: _getMainButtonIcon(),
                      color: _getMainButtonColor(),
                      onPressed: onMainButtonPress,
                      isLarge: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Helper methods per rendere il codice più pulito
  
  // Restituisce il colore dello stato
  Color _getStatusColor() {
    if (paused) return Colors.orange;
    if (buttonState == 'STOP') return Colors.green;
    return Colors.grey;
  }

  // Restituisce il testo dello stato
  String _getStatusText() {
    if (paused) return 'IN PAUSA';
    if (buttonState == 'STOP') return 'IN CORSO';
    return 'PRONTO';
  }

  // Restituisce l'icona del pulsante principale
  IconData _getMainButtonIcon() {
    switch (buttonState) {
      case 'START':
        return Icons.play_arrow_rounded;
      case 'STOP':
        return Icons.stop_rounded;
      default:
        return Icons.refresh_rounded;
    }
  }

  // Restituisce il colore del pulsante principale
  Color _getMainButtonColor() {
    switch (buttonState) {
      case 'START':
        return Colors.green;
      case 'STOP':
        return Colors.red;
      default:
        return Colors.blue;
    }
  }

  // Widget riutilizzabile per i pulsanti di controllo
  Widget _buildControlButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    bool isLarge = false,
    bool isEnabled = true,
  }) {
    final size = isLarge ? 80.0 : 60.0;
    final iconSize = isLarge ? 40.0 : 28.0;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: isEnabled ? color.withOpacity(0.3) : Colors.grey.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: isEnabled ? onPressed : null,
        backgroundColor: isEnabled ? color : Colors.grey.shade300,
        elevation: 0,
        heroTag: icon.toString(),
        child: Icon(
          icon,
          size: iconSize,
          color: Colors.white,
        ),
      ),
    );
  }

  // Metodo chiamato quando il widget viene distrutto
  @override
  void dispose() {
    // Importante: fermiamo entrambi gli stream per evitare memory leak
    tickSubscription?.cancel();
    secSubscription?.cancel();
    secStreamController?.close();
    super.dispose();
  }
}