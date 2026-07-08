%==========================================================================
%
% Función grafico_tleStruct:
%
% Función que sirve para la creación de tleStruct, MJDEpoch, tiempo, 
% vectorTiempoOrbita y periodoMuestreoOrbita.
% Se trata del modo gráfico, es decir, que el usuario pueda meter 
% los valores deseados con ventanas emergentes, sin
% necesidad de modificar el código para la realización de pruebas.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% --------
% Opciones:
% --------
%   - Modo LEO por defecto: carga el TLE preseleccionado para las pruebas 
%     con satélites LEO.
%   - Modo MEO por defecto: carga el TLE preseleccionado para las pruebas 
%     con satélites MEO.
%   - Modo explorador de archivos: permite que el usuario seleccione el tle
%     que desee a través del explorador de archivos, ya sean 
%     archivos .tle o .txt.
%   - Modo Elementos Orbitales: permite que el usuario introduzca
%     manualmente los elementos orbitales (NORAD) para la posterior 
%     creación del tleStruct.
% ------
% INPUTS:
% ------
%   -
% ------
% OUTPUTS:
% ------
%   - tleStruct
%   - MJDEpoch
%   - tiempo
%   - vectorTiempoOrbita
%   - periodoMuestreoOrbita
%   - estado
%
%==========================================================================

function [tleStruct, MJDEpoch, tiempo, vectorTiempoOrbita, periodoMuestreoOrbita, estado] = grafico_tleStruct()

    listaModostleStruct = {'LEO por defecto: MetOp-C (Argos, Cospas-Sarsat).', 'MEO por defecto: Galileo-FM3 (GNSS, Cospas-Sarsat).', 'TLE por explorador de archivos.', 'Elementos Orbitales (TLE manual).'};
    [modotleStruct, tf] = listdlg('PromptString',{'Seleccione el modo de creación de la estructura TLE (tleStruct):'}, 'SelectionMode', 'single', 'ListString', listaModostleStruct, 'ListSize', [400 100], 'Name', 'Seleccionador de modo de creación del tleStruct');
    
    if ~tf
        % Cancel, presses Esc, or clicks the close button (X) devolverá un tf de 0
        estado = "No se ha seleccionado ningún modo de creación del tleStruct.\n";
        tleStruct = NaN; MJDEpoch = NaN; tiempo = NaN; vectorTiempoOrbita = NaN; periodoMuestreoOrbita = NaN;
        return;
    end
    
    switch modotleStruct
    
        case 1

            % Modo LEO por defecto:
            archivoTLE = 'Metop-C.txt';
            % Cantidad de tiempo en el que se va a propagar el vector de estado del
            % satélite hacia adelante (+) o hacia atrás (-) respecto de MJDEpoch [minutos]:
            tiempoFinal = 192; % [minutos]
            periodoMuestreoOrbita = 1; % [segundos]
            
            % Creación del vector de tiempo:
            vectorTiempoOrbita = 143:periodoMuestreoOrbita/60:tiempoFinal;
            % Obtención de tleStruct, MJDEpoch y tiempo:
            [tleStruct, MJDEpoch, tiempo] = TLE2tleStruct(archivoTLE, vectorTiempoOrbita);
            estado = 0;
            fprintf("========================================\n");
            fprintf('Archivo cargado para LEO por defecto: "%s".\n', archivoTLE);

        case 2   

            % Modo MEO por defecto:
            archivoTLE = 'GALILEO-FM3 GSAT0103.txt';
            % Cantidad de tiempo en el que se va a propagar el vector de estado del
            % satélite hacia adelante (+) o hacia atrás (-) respecto de MJDEpoch [minutos]:
            tiempoFinal = 200; % [minutos]
            periodoMuestreoOrbita = 1; % [segundos]
            
            % Creación del vector de tiempo:
            vectorTiempoOrbita = -80:periodoMuestreoOrbita/60:tiempoFinal;
            % Obtención de tleStruct, MJDEpoch y tiempo:
            [tleStruct, MJDEpoch, tiempo] = TLE2tleStruct(archivoTLE, vectorTiempoOrbita);
            estado = 0;
            fprintf("========================================\n");
            fprintf('Archivo cargado para MEO por defecto: "%s".\n', archivoTLE);

        case 3   

            % Modo explorador de archivos:
            fprintf("========================================\n");
            fprintf("Modo explorador de archivos seleccionado.\n");
            [filename, pathname] = uigetfile({'*.tle;*.txt','TLE Files (*.tle, *.txt)'}, 'Seleccione el archivo TLE');
            if ~filename
                % Cancel, presses Esc, or clicks the close button (X) devolverá un tf de 0
                estado = "No se ha seleccionado ningún modo de creación del archivo TLE.\n";
                tleStruct = NaN; MJDEpoch = NaN; tiempo = NaN; vectorTiempoOrbita = NaN; periodoMuestreoOrbita = NaN;
                return;
            end

            archivoTLE = fullfile(pathname, filename);
            
            
            % Se introducen los valores que aparecerán por defecto en el inputdlg:
            defectoFechasTLE = {'2026-2-12 09:30:00', '2026-2-12 10:15:00', '1'};
            
            % Opciones del dlg:
            opcionesFechasTLE.Resize = 'on';
            opcionesFechasTLE.WindowStyle = 'normal';
            
        
            enunciadosFechasTLE = {'Fecha de inicio de la órbita (yyyy-MM-dd HH:mm:ss):', 'Fecha de fin de la órbita (yyyy-MM-dd HH:mm:ss):', 'Sampleo [s]:'};
            % Creación del inputdlg:
            respuestaFechasTLE = inputdlg(enunciadosFechasTLE,...
                                        'Seleccionador de fechas TLE', [1 55], defectoFechasTLE, opcionesFechasTLE);
            
            % Control de salida del dlg:
            if isempty(respuestaFechasTLE)
                % Cancel, presses Esc, or clicks the close button (X) devolverá un empty cell array, { }.
                estado = "Se ha salido del modo seleccionador de fechas TLE.\n";
                tleStruct = NaN; MJDEpoch = NaN; tiempo = NaN; vectorTiempoOrbita = NaN; periodoMuestreoOrbita = NaN;
                return;
            end
        
            fechaInicio = datetime(respuestaFechasTLE{1}, 'InputFormat','yyyy-MM-dd HH:mm:ss');
            fechaFin = datetime(respuestaFechasTLE{2}, 'InputFormat','yyyy-MM-dd HH:mm:ss');
            periodoMuestreoOrbita = str2double(respuestaFechasTLE{3});
            vectorTiempoOrbita = 0:periodoMuestreoOrbita/60:minutes(fechaFin-fechaInicio);

            % Obtención de tleStruct, MJDEpoch y tiempo:
            [tleStruct, ~, ~] = TLE2tleStruct(archivoTLE, vectorTiempoOrbita);
            tleStruct.Epoch = mod(year(fechaInicio),100)*1000 + day(fechaInicio,'dayofyear') + seconds(timeofday(fechaInicio))/86400;
            MJDEpoch = Mjday(year(fechaInicio),month(fechaInicio),day(fechaInicio),hour(fechaInicio),minute(fechaInicio),second(fechaInicio));
            tiempo = datetime(MJDEpoch + vectorTiempoOrbita/1440, 'ConvertFrom','modifiedjuliandate', 'TimeZone','UTC');
                    
            estado = 0;

            fprintf('Archivo TLE cargado desde explorador de archivos: "%s".\n', archivoTLE);

        case 4

            % Modo Elementos Orbitales:
            % time,a,ecc,incl,RAAN,argp,nu
            % Como se trata de SGP4 basado en el Software de David Vallado,
            % Se hace que el modo SGP4 acepte NORAD: epoch mean motion (rev/day) mean anomaly e i Ω ω BSTAR

            ge = 398600.8; % Constante gravitacional de la Tierra [km^3/s^2]
            dosPi = 2*pi;
            MinutosPorDia = 1440;
            
            enunciadosEO = {'Fecha de inicio de la órbita (yyyy-MM-dd HH:mm:ss):', 'Fecha de fin de la órbita (yyyy-MM-dd HH:mm:ss):', 'Sampleo [s]:', ...
            'Excentricidad:', 'Inclinación:', 'Ascensión Recta del Nodo Ascendente (RAAN):', 'Argumento del Perigeo:', ...
            'Anomalía Media:', 'Movimiento Medio:', 'ExBStar:', 'BStar:'};

            defectoEO = {'2026-2-12 09:30:00', '2026-2-12 10:15:00', '1', ...
                         '0003', '90', '0', '0', ...
                         '90', '15.98', '0', '0'};

            respuestaEO = inputdlg(enunciadosEO, 'Elementos Orbitales', [1 60], defectoEO);

            % Control de salida del dlg:
            if isempty(respuestaEO)
                % Cancel, presses Esc, or clicks the close button (X) devolverá un empty cell array, { }.
                estado = "Se ha salido del modo Elementos Orbitales.\n";
                tleStruct = NaN; MJDEpoch = NaN; tiempo = NaN; vectorTiempoOrbita = NaN; periodoMuestreoOrbita = NaN;
                return;
            end
            
            fechaInicio = datetime(respuestaEO{1}, 'InputFormat','yyyy-MM-dd HH:mm:ss');
            fechaFin = datetime(respuestaEO{2}, 'InputFormat','yyyy-MM-dd HH:mm:ss');
            periodoMuestreoOrbita = str2double(respuestaEO{3});
            
            MeanMotion = str2double(respuestaEO{9});
            ExBStar = str2double(respuestaEO{10});
            BStar = str2double(respuestaEO{11})*1e-5*10^ExBStar;
            
            tleStruct.Epoch = mod(year(fechaInicio),100)*1000 + day(fechaInicio,'dayofyear') + seconds(timeofday(fechaInicio))/86400;
            tleStruct.SemiMajorAxis = (ge/(MeanMotion*2*pi/86400)^2 )^(1/3);
            tleStruct.Eccentricity = str2double(strcat('0.',respuestaEO{4}));
            tleStruct.Inclination = str2double(respuestaEO{5}) * (pi/180);
            tleStruct.RightAscensionOfAscendingNode = str2double(respuestaEO{6}) * (pi/180);
            tleStruct.ArgumentOfPeriapsis = str2double(respuestaEO{7}) * (pi/180);
            tleStruct.MeanAnomaly = str2double(respuestaEO{8}) * (pi/180);
            tleStruct.MeanMotion = MeanMotion * dosPi / MinutosPorDia;
            tleStruct.BStar = BStar;
            
            vectorTiempoOrbita = 0:periodoMuestreoOrbita/60:minutes(fechaFin-fechaInicio);
            MJDEpoch = Mjday(year(fechaInicio),month(fechaInicio),day(fechaInicio),hour(fechaInicio),minute(fechaInicio),second(fechaInicio));
            tiempo = datetime(MJDEpoch + vectorTiempoOrbita/1440, 'ConvertFrom','modifiedjuliandate', 'TimeZone','UTC');
            
            estado = 0;
            fprintf("========================================\n");
            fprintf("Se han introducido los Elementos Orbitales de forma manual.\n");

    end

end