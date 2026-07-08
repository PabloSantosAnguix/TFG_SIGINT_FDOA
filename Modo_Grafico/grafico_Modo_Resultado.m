%==========================================================================
%
% Función grafico_Modo_Resultado:
%
% Función que sirve para seleccionar el modo de resultados del sistema, 
% esto es, si realizará una ejecución detallada sin errores, múltiples 
% ejecuciones de Monte Carlo con error en posición y velocidad de la órbita
% del satélite, o múltiples ejecuciones de Monte Carlo con errores en
% frecuencia de la señal recibida desde el satélite.
% Se trata del modo gráfico, es decir, que el usuario pueda seleccionar 
% los valores deseados con ventanas emergentes, sin
% necesidad de modificar el código para la realización de pruebas.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% --------
% Opciones:
% --------
%   - Modo resultado una ejecución detallada sin errores.
%   - Modo resultado Monte Carlo con errores en posición y velocidad.
%   - Modo resultado Monte Carlo con errores en frecuencia.
% ------
% INPUTS:
% ------
%   -
% ------
% OUTPUTS:
% ------
%   - modoResultado
%   - espaciadoMaximo
%   - espaciadoMinimo
%   - N
%   - numeroMonteCarlo
%
%==========================================================================

function [modoResultado, espaciadoMaximo, espaciadoMinimo, N, numeroMonteCarlo, estado] = grafico_Modo_Resultado()

    % Inicialización del espaciado máximo y mínimo del Grid, número de 
    % muestras Doppler (N) y número de repeticiones de Monte Carlo:
    espaciadoMaximo = 0;
    espaciadoMinimo = 0;
    N = 0;
    numeroMonteCarlo = 0;
    
    % Creación de listdlg:
    listaModosResultado = {'Modo resultado una ejecución detallada sin errores.', 'Modo resultado Monte Carlo con errores en posición [m] y velocidad [m/s] del satélite.', 'Modo resultado Monte Carlo con errores en frecuencia estimada [Hz].'};
    [modoResultado, tf] = listdlg('PromptString',{'Seleccione el modo de resultados del sistema:'}, 'SelectionMode', 'single', 'ListString', listaModosResultado, 'ListSize', [500 100], 'Name', 'Seleccionador de modo de resultados del sistema');
    
    % Control de salida de listdlg:
    if ~tf
        % Cancel, presses Esc, or clicks the close button (X) devolverá un tf de 0
        estado = "No se ha seleccionado ningún modo de resultados del sistema.\n";
        return;
    end
    
    switch modoResultado
        case 1

            % Modo resultado una ejecución detallada sin errores
            fprintf("========================================\n");
            fprintf("Modo resultado una ejecución detallada sin errores.\n");
            
            % Se introducen los valores que aparecerán por defecto en el inputdlg:
            defectoDetallado = {'15','10','20'};
    
            % Opciones de inputdlg:
            opcionesDetallado.Resize = 'on';
            opcionesDetallado.WindowStyle = 'normal';
    
            % Creación del inputdlg:
            respuestaDetallado = inputdlg({'Espaciado máximo Grid - Grados:', 'Espaciado mínimo Grid - Grados:', 'Número de muestras Doppler (N):'},'Seleccionador ejecución detallada sin errores', [1 70], defectoDetallado, opcionesDetallado);
            
            % Control de salida de inputdlg:
            if isempty(respuestaDetallado)
                % Cancel, presses Esc, or clicks the close button (X) devolverá un empty cell array, { }.
                estado = "Se ha salido del modo ejecución detallada sin errores.\n";
                return;
            end

            % Almacenamiento de valores del dlg:
            espaciadoMaximo = str2double(respuestaDetallado{1});
            espaciadoMinimo = str2double(respuestaDetallado{2});
            N = str2double(respuestaDetallado{3});
            
            % Control de que espaciadoMaximo, espaciadoMinimo y N son números:
            if isnan(espaciadoMaximo) || isnan(espaciadoMinimo) || isnan(N)
                % Se ha introducido al menos un valor en espaciado máximo, espaciado mínimo, número de muestras (N) o número de Monte Carlo que no es un número.
                estado = "Se ha introducido al menos un valor en espaciado máximo, espaciado mínimo, número de muestras (N) o número de Monte Carlo que no es un número.\n";
                return;
            end
            
            % Control de que máximo debe ser mayor que espaciado mínimo.
            if espaciadoMinimo > espaciadoMaximo
                % El espaciado máximo debe ser mayor que espaciado mínimo.
                estado = "El espaciado máximo debe ser mayor que espaciado mínimo.\n";
                return;
            end
    
            estado = 0;
    
        case 2

            % Modo resultado Monte Carlo con errores en posición y velocidad:
            fprintf("========================================\n");
            fprintf("Modo resultado Monte Carlo con errores en posición [m] y velocidad [m/s] del satélite.\n");
            
            % Se introducen los valores que aparecerán por defecto en el inputdlg:
            defectoMonteCarlo = {'15','10','10', '1000'};
    
            % Opciones del dlg:
            opcionesMonteCarlo.Resize = 'on';
            opcionesMonteCarlo.WindowStyle = 'normal';
    
            % Creación del inputdlg:
            respuestaMonteCarlo = inputdlg({'Espaciado máximo Grid - Grados:', 'Espaciado mínimo Grid - Grados:', 'Número de muestras Doppler (N):', 'Número de repeticiones Monte Carlo:'},'Seleccionador Monte Carlo [m, m/s]', [1 70], defectoMonteCarlo, opcionesMonteCarlo);
            
            % Control de salida del dlg:
            if isempty(respuestaMonteCarlo)
                % Cancel, presses Esc, or clicks the close button (X) devolverá un empty cell array, { }.
                estado = "Se ha salido del modo resultado Monte Carlo con errores en posición y velocidad.\n";
                return;
            end

            % Almacenamiento de valores del dlg:
            espaciadoMaximo = str2double(respuestaMonteCarlo{1});
            espaciadoMinimo = str2double(respuestaMonteCarlo{2});
            N = str2double(respuestaMonteCarlo{3});
            numeroMonteCarlo = str2double(respuestaMonteCarlo{4});
            
            % Comprobación de que sólo se han introducido números:
            if isnan(espaciadoMaximo) || isnan(espaciadoMinimo) || isnan(N) || isnan(numeroMonteCarlo)
                % Se ha introducido al menos un valor en espaciado máximo, espaciado mínimo, número de muestras (N) o número de Monte Carlo que no es un número.
                estado = "Se ha introducido al menos un valor en espaciado máximo, espaciado mínimo, número de muestras (N) o número de Monte Carlo que no es un número.\n";
                return;
            end

            % Control de que máximo debe ser mayor que espaciado mínimo.
            if espaciadoMinimo > espaciadoMaximo
                % El espaciado máximo debe ser mayor que espaciado mínimo.
                estado = "El espaciado máximo debe ser mayor que espaciado mínimo.\n";
                return;
            end
    
            estado = 0;
    
        case 3
    
            % Modo resultado Monte Carlo con errores en frecuencia:
            fprintf("========================================\n");
            fprintf("Modo resultado Monte Carlo con errores en frecuencia estimada [Hz].\n");
            
            % Se introducen los valores que aparecerán por defecto en el inputdlg:
            defectoMonteCarloFrecuencia = {'15','10','10', '1000'};
    
            % Opciones del dlg:
            opcionesMonteCarloFrecuencia.Resize = 'on';
            opcionesMonteCarloFrecuencia.WindowStyle = 'normal';
    
            % Creación del inputdlg:
            respuestaMonteCarloFrecuencia = inputdlg({'Espaciado máximo Grid - Grados:', 'Espaciado mínimo Grid - Grados:', 'Número de muestras Doppler (N):', 'Número de repeticiones Monte Carlo:'},'Seleccionador Monte Carlo [Hz]', [1 70], defectoMonteCarloFrecuencia, opcionesMonteCarloFrecuencia);
            
            % Control de salida del dlg:
            if isempty(respuestaMonteCarloFrecuencia)
                % Cancel, presses Esc, or clicks the close button (X) devolverá un empty cell array, { }.
                estado = "Se ha salido del modo resultado Monte Carlo con errores en frecuencia.\n";
                return;
            end

            % Almacenamiento de valores del dlg:
            espaciadoMaximo = str2double(respuestaMonteCarloFrecuencia{1});
            espaciadoMinimo = str2double(respuestaMonteCarloFrecuencia{2});
            N = str2double(respuestaMonteCarloFrecuencia{3});
            numeroMonteCarlo = str2double(respuestaMonteCarloFrecuencia{4});
            
            % Comprobación de que sólo se han introducido números:
            if isnan(espaciadoMaximo) || isnan(espaciadoMinimo) || isnan(N) || isnan(numeroMonteCarlo)
                % Se ha introducido al menos un valor en espaciado máximo, espaciado mínimo, número de muestras (N) o número de Monte Carlo que no es un número.
                estado = "Se ha introducido al menos un valor en espaciado máximo, espaciado mínimo, número de muestras (N) o número de Monte Carlo que no es un número.\n";
                return;
            end

            % Control de que máximo debe ser mayor que espaciado mínimo.
            if espaciadoMinimo > espaciadoMaximo
                % El espaciado máximo debe ser mayor que espaciado mínimo.
                estado = "El espaciado máximo debe ser mayor que espaciado mínimo.\n";
                return;
            end
    
            estado = 0;
    end
end

