%==========================================================================
%
% Función grafico_Localizacion_Emisor:
%
% Función que sirve para seleccionar la ubicación o localización del 
% emisor a localizar.
% Se trata del modo gráfico, es decir, que el usuario pueda seleccionar 
% los valores deseados con ventanas y diálogos emergentes, sin
% necesidad de modificar el código para la realización de pruebas.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% --------
% Opciones:
% --------
%   - Modo por defecto: Ubica el emisor en una Latitud y Longitud por
%     pre-establecidas por defecto: Buendía, Cuenca, España.
%   - Modo GMS: Abre un inputdlg para meter Latitud y Longitud en Grados,
%     Minutos y Segundos (GMS).
%   - Modo GD: Abre un inputdlg para meter Latitud y Longitud 
%     en Grados Decimales (GD).
%   - Modo aleatorio: Establece al emisor en cualquier punto de la
%     superficie terrestre.
% ------
% INPUTS:
% ------
%   - 
% ------
% OUTPUTS:
% ------
%   - emisorLatitud
%   - emisorLongitud
%   - estado
%
%==========================================================================

function [emisorLatitud, emisorLongitud, estado] = grafico_Localizacion_Emisor()

    % Inicialización de Latitud y Longitud:
    emisorLatitud = 0;
    emisorLongitud = 0;

    % Creación del listdlg:
    listaModosEmisor = {'Localización por defecto (Buendía, Cuenca, España).', 'Introducir en GMS (Grados, Minutos, Segundos).', 'Introducir en GD (Grados Decimales).', 'Aleatorio.'};
    [modoEmisor, tf] = listdlg('PromptString',{'Seleccione el modo de creación de la ubicación del emisor (Latitud y Longitud):'}, 'SelectionMode', 'single', 'ListString', listaModosEmisor, 'ListSize', [500 100], 'Name', 'Seleccionador de modo de creación del emisor');
    
    % Control de salida de listdlg:
    if ~tf
        % Cancel, presses Esc, or clicks the close button (X) devolverá un tf de 0
        estado = "No se ha seleccionado ningún modo de creación de la ubicación del emisor.\n";
        return;
    end
    
    switch modoEmisor
        case 1

            % Modo por defecto: Buendía, Cuenca, España
            fprintf("========================================\n");
            fprintf("Modo localización del emisor por defecto seleccionado.\n");
            emisorLatitud = 40.366389;   % Inicialización de una Latitud por defecto
            emisorLongitud = -2.757500;  % Inicialización de una Longitud por defecto
            estado = 0;
            fprintf("Latitud y Longitud decimal del emisor en modo por defecto: %.6f, %.6f.\n", emisorLatitud, emisorLongitud);

        case 2

            % Modo GMS:
            fprintf("========================================\n");
            fprintf("Modo localización del emisor por GMS seleccionado.\n");
            
            % Valores por defecto del inputdlg:
            defectoGMS = {'40','21','59.0','N','2','45','27.0','O',};
            
            % Opciones del inputdlg:
            opcionesGMS.Resize = 'on';
            opcionesGMS.WindowStyle = 'normal';
    
            % Creación del inputdlg:
            respuestaGMS = inputdlg({'Latitud - Grados:', 'Latitud - Minutos:', 'Latitud - Segundos:', 'Latitud - Punto Cardinal (N/S):', 'Longitud - Grados:', 'Longitud - Minutos:', 'Longitud - Segundos:', 'Longitud - Punto Cardinal (E/O):'},'GMS - Emisor', [1 50], defectoGMS, opcionesGMS);
            
            % Control de salida del inputdlg:
            if isempty(respuestaGMS)
                % Cancel, presses Esc, or clicks the close button (X) devolverá un empty cell array, { }.
                estado = "Se ha salido del modo GMS.\n";
                return;
            end

            % Almacenamiento de los valores introducidos en el inputdlg de lat:
            latGrados = str2double(respuestaGMS{1});
            latMinutos = str2double(respuestaGMS{2});
            latSegundos = str2double(respuestaGMS{3});
            latitudCardinal = respuestaGMS{4};
            
            % Obtención de la Latitud:
            emisorLatitud = latGrados + latMinutos/60 + latSegundos/3600;
            
            % Control de Latitud: sólo puede tomar como valor N o S:
            if latitudCardinal ~= 'N' && latitudCardinal ~= 'S'
                % Latitud del hemisferio sólo puede tomar como valor N o S
                estado = "El punto cardinal para la Latitud sólo puede tomar como valor N o S.\n";
                return;
            end
    
            % Si la Latitud es 'S', poner en negativo:
            if latitudCardinal == 'S'
                emisorLatitud = -emisorLatitud;
            end
    
            % Almacenamiento de los valores introducidos en el inputdlg de long:
            longGrados = str2double(respuestaGMS{5});
            longMinutos = str2double(respuestaGMS{6});
            longSegundos = str2double(respuestaGMS{7});
            longitudCardinal = respuestaGMS{8};
            
            % Obtención de la Longitud:
            emisorLongitud = longGrados + longMinutos/60 + longSegundos/3600;
            
            % Control de Long.: sólo puede tomar como valor E u O:
            if longitudCardinal ~= 'E' && longitudCardinal ~= 'O'
                % Longitud del hemisferio sólo puede tomar como valor E u O
                estado = "El punto cardinal para la Longitud sólo puede tomar como valor E u O.\n";
                return;
            end
    
            % Si la Long. es 'O', poner en negativo:
            if longitudCardinal == 'O'
                emisorLongitud = -emisorLongitud;
            end
            
            % Control de que Latitud y Longitud sean números:
            if isnan(emisorLatitud) || isnan(emisorLongitud)
                % Se ha introducido al menos un valor en Latitud y Longitud que no es un número.
                estado = "Se ha introducido al menos un valor en Latitud y Longitud que no es un número.\n";
                return;
            end

            % Control de límites de Latitud:
            if emisorLatitud < -90 || emisorLatitud > 90
                % Se ha introducido un valor no comprendido entre -90 y 90 grados.
                estado = "La Latitud del emisor debe tomar un valor comprendido entre -90 y 90 grados.\n";
                return;
            end

            % Control de límites de Longitud:
            if emisorLongitud < -179.999999 || emisorLongitud > 180
                % Se ha introducido un valor no comprendido entre -179.999999 y 180 grados.
                estado = "La Longitud del emisor debe tomar un valor comprendido entre -179.999999 y 180 grados.\n";
                return;
            end

            estado = 0;
            fprintf("Latitud y Longitud decimal del emisor en modo GMS: %.6fº, %.6fº.\n", emisorLatitud, emisorLongitud);
    
        case 3
    
            % Modo GD:
            fprintf("========================================\n");
            fprintf("Modo localización del emisor por GD seleccionado.\n")
            
            % Valores por defecto del inputdlg:
            defectoGD = {'40.366389', '-2.757500'};
            
            % Opciones del inputdlg:
            opcionesGD.Resize = 'on';
            opcionesGD.WindowStyle = 'normal';
            
            % Creación del inputdlg:
            respuestaGD = inputdlg({'Introduce Latitud decimal (º):', 'Introduce Longitud decimal (º):'}, 'GD - Emisor', [1 50], defectoGD, opcionesGD);
    
            % Control de salida del inputdlg:
            if isempty(respuestaGD)
                % Cancel, presses Esc, or clicks the close button (X) devolverá un empty cell array, { }.
                estado = "Se ha salido del modo GD.\n";
                return;
            end
    
            % Almacenamiento de los valores introducidos en el inputdlg de lat y long:
            emisorLatitud = str2double(respuestaGD{1});
            emisorLongitud = str2double(respuestaGD{2});
    
            % Control de que Latitud y Longitud sean números:
            if isnan(emisorLatitud) || isnan(emisorLongitud)
                % Se ha introducido al menos un valor que no es un número
                estado = "Se ha introducido al menos un valor en Latitud y Longitud que no es un número.\n";
                return;
            end

            % Control de límites de Latitud:
            if emisorLatitud < -90 || emisorLatitud > 90
                % Se ha introducido un valor no comprendido entre -90 y 90 grados.
                estado = "La Latitud del emisor debe tomar un valor comprendido entre -90 y 90 grados.\n";
                return;
            end

            % Control de límites de Longitud:
            if emisorLongitud < -179.999999 || emisorLongitud > 180
                % Se ha introducido un valor no comprendido entre -180 y 180 grados.
                estado = "La Longitud del emisor debe tomar un valor comprendido entre -179.999999 y 180 grados.\n";
                return;
            end

            estado = 0;
            fprintf("Latitud y Longitud decimal del emisor en modo GD: %.6fº, %.6fº.\n", emisorLatitud, emisorLongitud);
    
        case 4
    
            % Modo Aleatorio
            fprintf("========================================\n");
            fprintf("Modo localización del emisor aleatorio seleccionado.\n");
            % emisorLatitud = -90.000000 + (180.000000)*rand(1);  % Inicialización de una Latitud aleatoria, desconocida.
            emisorLatitud = asind(2*rand(1) - 1);                 % Inicialización de una Latitud aleatoria, desconocida.
            emisorLongitud = -179.999999 + (360.000000)*rand(1);  % Inicialización de una Longitud aleatoria, desconocida.

            estado = 0;
            fprintf("Latitud y Longitud decimal del emisor en modo aleatorio: %.6fº, %.6fº.\n", emisorLatitud, emisorLongitud);
    end

end