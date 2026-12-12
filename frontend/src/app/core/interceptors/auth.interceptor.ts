import { HttpErrorResponse, HttpInterceptorFn } from '@angular/common/http';
import { inject } from '@angular/core';
import { Router } from '@angular/router';
import { catchError, throwError } from 'rxjs';
import { AuthService } from '../../services/auth.service';
import { AvisoService } from '../../services/aviso.service';
import { ModalService } from '../../services/modal.service';
import { API_URL } from '../config/api.config';

export const authInterceptor: HttpInterceptorFn = (req, next) => {
  const authService = inject(AuthService);
  const modalService = inject(ModalService);
  const avisoService = inject(AvisoService);
  const router = inject(Router);
  const token = authService.token();
  const esApi = req.url.startsWith(API_URL);

  if (token && esApi) {
    req = req.clone({ setHeaders: { Authorization: `Bearer ${token}` } });
  }

  return next(req).pipe(
    catchError((error: unknown) => {
      // SC-06: el token venció (8 h) o dejó de ser válido. Se cierra la sesión
      // y se pide iniciar sesión otra vez, en lugar de dejar la pantalla sin datos.
      if (error instanceof HttpErrorResponse && error.status === 401 && token && esApi) {
        authService.logout();
        router.navigate(['/']);
        modalService.openLogin();
      }

      // SC-06: el usuario no tiene permiso para esa acción (por ejemplo, otra capilla).
      if (error instanceof HttpErrorResponse && error.status === 403 && esApi) {
        avisoService.mostrar(error.error?.mensaje ?? 'No tiene permiso para realizar esta acción.');
      }

      return throwError(() => error);
    })
  );
};
