import { Injectable, signal } from '@angular/core';

/** Aviso breve en pantalla (SC-06), por ejemplo cuando el backend responde 403. */
@Injectable({ providedIn: 'root' })
export class AvisoService {
  readonly mensaje = signal<string | null>(null);
  private temporizador: ReturnType<typeof setTimeout> | null = null;

  mostrar(mensaje: string, duracionMs = 5000) {
    this.mensaje.set(mensaje);
    if (this.temporizador) {
      clearTimeout(this.temporizador);
    }
    this.temporizador = setTimeout(() => this.cerrar(), duracionMs);
  }

  cerrar() {
    this.mensaje.set(null);
    if (this.temporizador) {
      clearTimeout(this.temporizador);
      this.temporizador = null;
    }
  }
}
