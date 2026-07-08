%==========================================================================
%
% Función barra_Command_Window_Frecuencia:
%
% Función que sirve para imprimir por Command Window una barra de progreso 
% de las ejecuciones que utilicen Monte Carlo y error en frecuencia.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - e
%   - j
%   - N
%   - errorFrecuencia
%   - numeroMonteCarlo
%   - longitudUltima
% ------
% OUTPUTS:
% ------
%   - longitudUltima
%
%==========================================================================

function longitudUltima = barra_Command_Window_Frecuencia(e,j,N,errorFrecuencia,numeroMonteCarlo, longitudUltima)

    % Dibujar barra de progreso por Command Window:
    anchoBarra = 20; % Ancho de la barra
    progreso = (j-3) / (N-3);
    llenado = round(anchoBarra * progreso);
    barra = [repmat('*',1,llenado), repmat('-',1,anchoBarra-llenado)];
    mensaje = sprintf('Calculando para un error de [%g], y N = %d muestras Doppler (%d repeticiones de Monte Carlo) | [%s] %3.0f%%', ...
            errorFrecuencia(e), j, numeroMonteCarlo, barra, progreso*100);
    % Se elimina el texto anterior:
    fprintf(repmat('\b',1,longitudUltima));
    % Impresión de nuevo texto:
    fprintf('%s', mensaje);
    longitudUltima = length(mensaje);
    
end

