%==========================================================================
%
% Función grafico_Orbitas:
%
% Función que sirve para obtener el número de órbitas del 
% escenario (numeroOrbitas), su ocupación (satelitesMismaOrbita), 
% el "espaciado" entre órbitas (RightAscensionOfAscendingNodeDesviacion),
% así como la "separación" entre satélites de la misma 
% órbita (MeanAnomalyDesviacion).
% Se trata del modo gráfico, es decir, que el usuario pueda meter 
% los valores deseados con ventanas emergentes, sin
% necesidad de modificar el código para la realización de pruebas.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% -------------------
% Entradas de diálogo:
% -------------------
%   - Número de órbitas: El usuario deberá introducir cuántas órbitas
%     desea en el escenario.
%   - Satélites misma órbita: El usuario deberá introducir cuántos
%     satélites desea en cada órbita (ocupación).
%   - Desviación de Mean Anomaly (º): El usuario deberá introducir la 
%     "separación" entre satélites de la misma órbita, en grados.
%   - Desviación de Right Ascension Of Ascending Node (º): El usuario 
%     deberá introducir el "espaciado" entre órbitas, en grados.
% ------
% INPUTS:
% ------
%   -
% ------
% OUTPUTS:
% ------
%   - numeroOrbitas
%   - satelitesMismaOrbita
%   - MeanAnomalyDesviacion
%   - RightAscensionOfAscendingNodeDesviacion
%   - estado
%
%==========================================================================

function [numeroOrbitas, satelitesMismaOrbita, MeanAnomalyDesviacion, RightAscensionOfAscendingNodeDesviacion, estado] = grafico_Orbitas()
    
    % Inicialización de variables: por defecto, una órbita para un satélite:
    numeroOrbitas = 1;
    satelitesMismaOrbita = 1;
    MeanAnomalyDesviacion = 0;
    RightAscensionOfAscendingNodeDesviacion = 0;
    
    % Se introducen los valores que aparecerán por defecto en el inputdlg:
    defectoOrbitas = {'10','1','4','36'};
    
    % Opciones del dlg:
    opcionesOrbitas.Resize = 'on';
    opcionesOrbitas.WindowStyle = 'normal';
    
    % Creación del inputdlg:
    respuestaOrbitas = inputdlg({'Número de órbitas:', 'Satélites misma órbita:', ...
                                'Desviación de Mean Anomaly (º):', 'Desviación de Right Ascension Of Ascending Node (º):'},...
                                'Seleccionador de órbitas', [1 55], defectoOrbitas, opcionesOrbitas);
    
    % Control de salida del dlg:
    if isempty(respuestaOrbitas)
        % Cancel, presses Esc, or clicks the close button (X) devolverá un empty cell array, { }.
        estado = "Se ha salido del modo Órbitas.\n";
        return;
    end

    % Almacenamiento de valores del dlg:
    numeroOrbitas = str2double(respuestaOrbitas{1}) ;
    satelitesMismaOrbita = str2double(respuestaOrbitas{2});
    MeanAnomalyDesviacion = str2double(respuestaOrbitas{3}) * (pi/180);                   % Se añade el * (pi/180) dado que al hacer SGP4 se realiza esa conversión.
    RightAscensionOfAscendingNodeDesviacion = str2double(respuestaOrbitas{4}) * (pi/180); % Se añade el * (pi/180) dado que al hacer SGP4 se realiza esa conversión.
    
    % Comprobación de que sólo se han introducido números:
    if isnan(numeroOrbitas) || isnan(satelitesMismaOrbita) || isnan(MeanAnomalyDesviacion) || isnan(RightAscensionOfAscendingNodeDesviacion)
        % Se ha introducido al menos un valor que no es un número
        estado = "Se ha introducido al menos un valor en la definición de las órbitas que no es un número.\n";
        return;
    end
    
    % Comprobación de que hay al menos un satélite y una órbita:
    if numeroOrbitas <1 || satelitesMismaOrbita < 1
        % Se necesita al menos un satélite y una órbita
        estado = "Se necesita al menos un satélite y una órbita.\n";
        return;
    end
    
    estado = 0;

    fprintf("========================================\n");
    fprintf("Se han elegido el número de órbitas y ocupación para el sistema.\n");
end