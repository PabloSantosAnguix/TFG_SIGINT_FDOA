%==========================================================================
%
% Función grafico_Modo_Ejecucion:
%
% Función que sirve para seleccionar el modo de ejecución del sistema, 
% esto es, si se realizará la búsqueda del emisor desde un sólo satélite 
% o desde dos. 
% Primero se comprueba si es posible desde dos satélites, en caso 
% contrario, sólo existirá la opción de buscar desde un satélite.
% Se trata del modo gráfico, es decir, que el usuario pueda seleccionar 
% los valores deseados con ventanas emergentes, sin
% necesidad de modificar el código para la realización de pruebas.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% --------
% Opciones:
% --------
%   - FDOA 1 Satélite
%   - FDOA 2 Satélites (si existe la opción)
% ------
% INPUTS:
% ------
%   - dosSatelites
% ------
% OUTPUTS:
% ------
%   - modoEjecucion
%
%==========================================================================

function [modoEjecucion, estado] = grafico_Modo_Ejecucion(dosSatelites)
    % El primer paso es comprobar si existen en el escenario dos satélites
    % viables para la búsqueda del emisor:
    if dosSatelites
        % Hay dos satélites viables, por lo que existirán ambos modos:
        listaModosEjecucion = {'FDOA 1 satélite.', 'FDOA 2 satélites.'};
        [modoEjecucion, tf] = listdlg('PromptString',{'Seleccione el modo de ejecución del sistema FDOA:'}, 'SelectionMode', 'single', 'ListString', listaModosEjecucion, 'ListSize', [400 100], 'Name', 'Seleccionador modo de ejecución FDOA');
        
        % Control de salida del listdlg:
        if ~tf
            % Cancel, presses Esc, or clicks the close button (X) devolverá un tf de 0
            estado = "No se ha seleccionado ningún modo de ejecución del sistema FDOA.\n";
            return;
        else
            estado = 0;
        end
        if modoEjecucion == 1
            fprintf("========================================\n");
            fprintf("Se ha seleccionado el modo de ejecución FDOA 1 satélite.\n");
        else
            fprintf("========================================\n");
            fprintf("Se ha seleccionado el modo de ejecución FDOA 2 satélites.\n");
        end
                
    else
        % Sólo hay un satélite viable, por lo que sólo existirá un modo:
        listaModosEjecucion = {'FDOA 1 satélite.'};
        [modoEjecucion, tf] = listdlg('PromptString',{'Seleccione el modo de ejecución del sistema FDOA:'}, 'SelectionMode', 'single', 'ListString', listaModosEjecucion, 'ListSize', [400 100], 'Name', 'Seleccionador modo ejecución FDOA');
        
        % Control de salida del listdlg:
        if ~tf
            % Cancel, presses Esc, or clicks the close button (X) devolverá un tf de 0
            estado = "No se ha seleccionado ningún modo de ejecución del sistema FDOA.\n";
            return;
        else
            estado = 0;
        end
        fprintf("========================================\n");
        fprintf("Se ha seleccionado el modo de ejecución FDOA 1 Satélite.\n");
    end
  
end