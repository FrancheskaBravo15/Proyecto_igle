import { Component, inject } from '@angular/core';
import { AvisoService } from '../../services/aviso.service';

@Component({
  selector: 'app-aviso',
  standalone: true,
  template: `
    @if (aviso.mensaje(); as mensaje) {
      <div class="aviso" role="alert">
        <span>{{ mensaje }}</span>
        <button type="button" (click)="aviso.cerrar()" aria-label="Cerrar aviso">×</button>
      </div>
    }
  `,
  styles: [`
    .aviso {
      position: fixed;
      top: 88px;
      right: 24px;
      z-index: 2000;
      display: flex;
      align-items: center;
      gap: 16px;
      max-width: 420px;
      padding: 14px 18px;
      border-radius: 10px;
      background: #FFF4E5;
      border-left: 5px solid var(--primary, #6B3315);
      color: #3A2A1A;
      box-shadow: 0 6px 20px rgba(0, 0, 0, 0.15);
      font-size: 0.95rem;
    }
    button {
      border: none;
      background: transparent;
      font-size: 1.4rem;
      line-height: 1;
      cursor: pointer;
      color: inherit;
    }
  `]
})
export class AvisoComponent {
  protected aviso = inject(AvisoService);
}
