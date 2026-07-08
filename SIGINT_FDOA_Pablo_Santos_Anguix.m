%==========================================================================
% 
% Trabajo de Fin de Grado:
%
% Signals Intelligence: Localización pasiva de emisores terrestres 
% mediante técnicas FDOA a bordo de satélites LEO y MEO.
%
%==========================================================================
%
% Autor:
% 
% Pablo Santos Anguix
% Grado en Ingeniería en Sistemas de Telecomunicación
% Universidad Rey Juan Carlos
% p.santos.2017@alumnos.urjc.es
%
%==========================================================================
%
% Resumen: La función del programa es la geolocalización de fuentes de 
% radiación de forma de onda continua mediante el uso de técnicas FDOA a 
% bordo de satélites LEO/MEO.
% 
%==========================================================================
% 
% Anotaciones varias:
%
% La parte de Monte Carlo se puede ejecutar con un "parfor" (Parallel
% Computing Toolbox) para ajecuciones más rápidas, o con un "for" normal si
% no se posee el Toolbox.
% Para habilitar o no el procesado paralelo, descomentar o comentar:
%   - delete(gcp('nocreate'));
%   - parpool("threads");
%   - parfor indiceMonteCarlo = 1:numeroMonteCarlo
%
% En un principio se utilizó el Satellite Communications Toolbox de MATLAB
% para crear el escenario, obtener accesos en tiempo y su representación, 
% así como el Aerospace Toolbox de MATLAB para leer archivos TLE y obtener
% valores de posición y velocidad de los satélites a través del tiempo con
% la función propagateOrbit(), que utiliza el algoritmo SPG4 (Simplified
% General Perturbations-4).
%
%--------------------------------------------------------------------------
% Para la representación de la Tierra y fondo de Vía Láctea en el escenario 
% se ha utilizado y modificado el código de MATLAB Central llamado:
% "3D Earth and Celestial Bodies (planet3D)", 
% creado por Tamas Kis (2021), distribuido bajo licencia MIT.
%
% https://es.mathworks.com/matlabcentral/fileexchange/86483-3d-earth-and-celestial-bodies-planet3d
%
%--------------------------------------------------------------------------
% Para hallar los valores de posición y velocidad de los satélites se ha 
% utilizado y modificado el código de MATLAB Central llamado "SGP4",
% que se trata de una modificación realizada por Meysam Mahooti sobre el 
% código original obtenido en CelesTrack basado en el paper AIAA 2006-6753 
% de David A. Vallado.
% Se distribuye bajo licencia BSD de 3 cláusulas. 
% Se ha utilizado y/o modificado conforme a los términos de dicha licencia.
%
% https://es.mathworks.com/matlabcentral/fileexchange/62013-sgp4
% https://celestrak.org/publications/AIAA/2006-6753/
%
%--------------------------------------------------------------------------
% ATENCIÓN: La tabla Earth Orientation Parameters (EOP) se 
% debe obtener de la siguiente página web:
%
% https://celestrak.org/SpaceData/
%
% En ella se encuentra dentro de la tabla:
% Earth Orientation Parameter (EOP) Data -> Legacy starting 1962 Jan 01
% Si se utiliza un TLE de un año distinto a los presentes en la tabla (por
% ejemplo, que sea 2027 y la tabla esté hasta el 2026, el programa NO
% funcionará.
%==========================================================================

%% Paso 0) Limpiar MATLAB, dar formato, añadir paths, precargar imágenes y definir constantes.

% Cerrar cualquier ventana abierta de MATLAB, limpiar el Workspace 
% y limpiar el Command Window:

close all;
% Sólo descomentar el clear all si se modifican funciones
% clear all;
clear variables;
clc;

% Mostrar más dígitos de los números por pantalla:
format long g;

% Añadir el path a distintas carpetas del programa:
addpath('planet3D', 'SGP4_Vectorized', 'TLEs', 'Figuras_Resultados', ...
        'Modo_Grafico', 'Auxiliares', 'TLEs/EUMETSAT');

% Precargar imágenes para reducir el tiempo de ejecución:
imagenTierra    = imread('Tierra.png');
imagenViaLactea = imread('ViaLactea.png');

% Definir constantes:
constante = constantes_Astro_Mate;

%% Paso 1) Creación de la localización del emisor en LLA y ECEF. %%%%%%%%%%

fprintf("Inicio de ejecución.\n");

% Por defecto en Buendía, Cuenca, Castilla-La Mancha, España.
% 40°21'59.0"N 2°45'27.0"O -> 40.366389, -2.757500; (GMS -> GD).
% GMS: Grados Minutos Segundos
% GD: Grados Decimales
% Se puede introducir los valores manualmente en el código o hacerlo de
% forma gráfica.

%--- Forma Gráfica --------------------------------------------------------
%%% Descomentar para forma gráfica %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
[emisorLatitud, emisorLongitud, estado] = grafico_Localizacion_Emisor;
if not(isnumeric(estado))
    fprintf(2, estado);
    return;
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%--------------------------------------------------------------------------

%--- Forma Manual ---------------------------------------------------------
%%% Descomentar para una ubicación manual determinada en GMS %%%%%%%%%%%%%%
% latitudGrados = 40;
% latitudMinutos = 21;
% latitudSegundos = 59.0;
% cardenalLatitud = 'N';
% if cardenalLatitud == 'S'
%     emisorLatitud = -emisorLatitud;
% end
% emisorLatitud = latitudGrados + latitudMinutos/60 + latitudSegundos/3600;
% 
% longitudGrados = 2;
% longitudMinutos = 45;
% longitudSegundos = 27.0;
% cardenalLongitud = 'O';
% emisorLongitud = longitudGrados + longitudMinutos/60 + longitudSegundos/3600;
% if cardenalLongitud == 'O'
%     emisorLongitud = -emisorLongitud;
% end
% emisorLongitud = longitudGrados + longitudMinutos/60 + longitudSegundos/3600;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%% Descomentar para una ubicación manual determinada en GD %%%%%%%%%%%%%%%
% emisorLatitud = 40.366389;   % Inicializar una Latitud determinada.
% emisorLongitud = -2.757500;  % Inicializar una Longitud determinada.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%% Descomentar para una ubicación manual aleatoria %%%%%%%%%%%%%%%%%%%%%%%
% emisorLatitud = asind(2*rand(1) - 1);                % Inicializar una Latitud aleatoria, desconocida.
% emisorLongitud = -179.999999 + (360.000000)*rand(1); % Inicializar una Longitud aleatoria, desconocida.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%--------------------------------------------------------------------------

emisorAltitud = 0;                                        % SIEMPRE 0. Inicialización de una Altitud, en tierra.
emisorLLA = [emisorLatitud emisorLongitud emisorAltitud]; % Latitude Longitude Altitude localización del emisor.
emisorECEF = latlonalttoecef(emisorLLA, constante);       % Earth Centered Earth Fixed  localización del emisor.

%% Paso 2) se obtienen el tleStruct, MJDEpoch y tiempo del satélite. %%%%%%

%--- Forma Gráfica --------------------------------------------------------
%%% Descomentar para forma gráfica %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
[tleStruct, MJDEpoch, tiempo, vectorTiempoOrbita, periodoMuestreoOrbita, estado] = grafico_tleStruct;
if not(isnumeric(estado))
    fprintf(2, estado);
    return;
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%--------------------------------------------------------------------------

%--- Forma Manual ---------------------------------------------------------
%%% Descomentar para generar tleStruct de forma manual %%%%%%%%%%%%%%%%%%%%
% % Nombre del archivo TLE:
% archivoTLE = 'ISS.txt';
% 
% % Cantidad de tiempo en el que se va a propagar el vector de estado del
% % satélite hacia adelante (+) o hacia atrás (-) respecto de MJDEpoch [minutos]:
% tiempoFinal = 250; % [minutos]
% periodoMuestreoOrbita = 1; % [segundos]
% 
% % Creación del vector de tiempo:
% vectorTiempoOrbita = 0:periodoMuestreoOrbita/60:tiempoFinal;
% % Se obtienen tleStruct, MJDEpoch y tiempo:
% [tleStruct, MJDEpoch, tiempo] = TLE2tleStruct(archivoTLE, vectorTiempoOrbita);
% 
% % Si se desea modificar algún parámetro orbital del tleStruct, se puede hacer de la siguiente manera:
% % En muchos se añade "* (pi/180)" dado que al hacer SGP4 se realiza esa conversión.
% % tleStruct.Name = "MODIFICADO";
% % tleStruct.Epoch = MODIFICADO;
% % tleStruct.SatelliteCatalogNumber = MODIFICADO;
% % tleStruct.InternationalDesignator = "MODIFICADO";
% % tleStruct.ElsetClassification = "MODIFICADO";
% % tleStruct.RevolutionNumber = MODIFICADO;
% % tleStruct.EphemerisType = 'MODIFICADO';
% % tleStruct.MeanAnomaly = MODIFICADO * (pi/180);
% % tleStruct.RightAscensionOfAscendingNode = MODIFICADO * (pi/180);
% % tleStruct.ArgumentOfPeriapsis = MODIFICADO * (pi/180);
% % tleStruct.Inclination = MODIFICADO * (pi/180);
% % tleStruct.Eccentricity = MODIFICADO;
% % tleStruct.MeanMotion = MODIFICADO * 2*pi/1440;
% % tleStruct.BStar = BStar;
%--------------------------------------------------------------------------

%% Paso 3) Creación de los satélites. %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%--- Forma Gráfica --------------------------------------------------------
%%% Descomentar para forma gráfica %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
[numeroOrbitas, satelitesMismaOrbita, MeanAnomalyDesviacion, RightAscensionOfAscendingNodeDesviacion, estado] = grafico_Orbitas;
if not(isnumeric(estado))
    fprintf(2, estado);
    return;
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%--------------------------------------------------------------------------

%--- Forma Manual ---------------------------------------------------------
%%% Descomentar para ocupación y espaciado de las órbitas de forma manual %
% % Se define el número de órbitas y el número de satélites por órbita (ocupación):
% numeroOrbitas = 10;
% satelitesMismaOrbita = 1;
% 
% MeanAnomalyDesviacion = DESVIACION * (pi/180);                   % Se añade el * (pi/180) dado que al hacer SGP4 se realiza esa conversión.
% RightAscensionOfAscendingNodeDesviacion = DESVIACION * (pi/180); % Se añade el * (pi/180) dado que al hacer SGP4 se realiza esa conversión.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Definición del número de satélite(s) en total:
numeroSatelites = numeroOrbitas * satelitesMismaOrbita;   % Número de órbitas por satélites por órbita para obtener el total de satélite(s).

% Definir RAAN y Mean Anomaly iniciales:
rightAscensionOfAscendingNodeInicial = tleStruct.RightAscensionOfAscendingNode;
MeanAnomalyInicial = tleStruct.MeanAnomaly;

% Inicialización de variables:
intervalos = cell(1, numeroSatelites);
tablaSatTPV = cell(1, numeroOrbitas*satelitesMismaOrbita);
nombresSatelites = strings(1, numeroOrbitas*satelitesMismaOrbita);

% Iteración de número de órbitas y de satélites en esas órbitas:
for i = 1:numeroOrbitas
    for j = 1:satelitesMismaOrbita
        
        % Se guardan los "nombres" de cada satélite: "Satelite1", "Satelite2"...
        nombresSatelites((i - 1) * satelitesMismaOrbita + j) = 'Satelite'+string((i - 1) * satelitesMismaOrbita + j);

        % Se modifican si aplica Mean Anomaly y Right Ascension Of Ascending Node para crear órbitas y ocupaciones distintas:
        tleStruct.MeanAnomaly = MeanAnomalyInicial - (j-1)*MeanAnomalyDesviacion;
        tleStruct.RightAscensionOfAscendingNode = rightAscensionOfAscendingNodeInicial - (i-1)*RightAscensionOfAscendingNodeDesviacion;

        % Se obtienen las posiciones y velocidades del satélite en base a "vectorTiempoOrbita" y "tleStruct". Se obtienen las coordenadas en ECEF:
        % Por defecto devuelve en SGP4. Como cuarto argumento acepta o "fixed-frame" (ECEF), o "eci", o "true-of-date":
        [posiciones,velocidades] = propagate_Orbit(vectorTiempoOrbita, tleStruct, MJDEpoch, "fixed-frame", constante);
        
        % Se crea un cell que contiene cada satélite con sus tiempos, posiciones y velocidades:
        tablaSatTPV{(i - 1) * satelitesMismaOrbita + j} = addvars(timetable(tiempo', posiciones', 'VariableNames', {'Posiciones'}), velocidades', 'NewVariableNames', 'Velocidades');

        % Se obtienen los intervalos de acceso de cada satélite, es decir, 
        % los tiempos en que la señal del emisor actúa sobre el satélite:
        intervalos{(i - 1) * satelitesMismaOrbita + j} = access_Intervals(tablaSatTPV, emisorECEF, (i - 1) * satelitesMismaOrbita + j);

    end
end

% Creación de una tabla que contiene cada satélite con sus tiempos, posiciones y velocidades. Se añaden sus nombres (nombresSatelites, ejemplo: Satelite1):
tablaSatTPV = array2table(tablaSatTPV, 'VariableNames', nombresSatelites);

% Si no hay accesos en tiempo para los satélites y órbitas definidas, se para la ejecución:
for i = 1:length(intervalos)
    if istable(intervalos{1,i})
        % Se encuentra un acceso, se detiene la iteración:
        fprintf("Se ha encontrado un acceso para las órbitas y satélites definidos.\n");
        break;
    end
    if i == length(intervalos)
        % No se encuentra ningún acceso, se detiene el programa:
        fprintf("No se ha encontrado ningún acceso para las órbitas y satélites definidos.\n");
        return;
    end
end

%% Paso 4) Creación de los accesos en tiempo. %%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Ejemplo: StartTime 01-Jan-2025 12:41:40 y EndTime 01-Jan-2025 12:52:00
% Se debe buscar esos instantes en el vector de tiempos para cada satélite,
% dado que son los únicos de interés (Cuando hay interferencia):

% Inicialización de variables:
nombresSatelites2 = strings(1);
tablaSatATPVD = cell(1);

% Iteración de todos los satélites:
for i = 1:numeroSatelites
    accesoAux = 1;
    % Un satélite puede no tener accesos en cierto tiempo. Control:
    if istable(intervalos{1,i})
        nombresAccesos = strings(1, max(intervalos{i}.IntervalNumber(:)));
        for j = 1:max(intervalos{i}.IntervalNumber(:)) % Iteración sobre el número de accesos de cada satélite
            % Se encuentra el inicio y fin del acceso del Satélite auxiliar:
            indiceTiempoInicial = find(datetime(tiempo) == datetime(intervalos{i}.StartTime(j)));
            indiceTiempoFinal = find(datetime(tiempo) == datetime(intervalos{i}.EndTime(j)));
    
            % Se consideran únicamente los instantes de interés, es decir, aquellos en los que existe interferencia:
            tablaSatATPVD{i}{j} = tablaSatTPV{1,i}{1}(indiceTiempoInicial:indiceTiempoFinal,:);

            % Se guardan los "accesos" de cada satélite: "Acceso1", "Acceso2"...
            nombresAccesos(accesoAux) = 'Acceso'+string(accesoAux);
            accesoAux = accesoAux + 1;
        end
    
        tablaSatATPVD{i} = array2table(tablaSatATPVD{i}, 'VariableNames', nombresAccesos);
    else
        tablaSatATPVD{i} = NaN;
    end
    nombresSatelites2(i) = 'Satelite'+string(i);
end

% Se guardan los "nombres" de cada satélite: "Satelite1", "Satelite2"...
tablaSatATPVD = array2table(tablaSatATPVD, 'VariableNames', nombresSatelites2);

% Elección de qué satélite analizar (para su primera pasada): se elige el que
% más muestras tenga. También se selecciona el segundo satélite si lo hay:

% Inicialización de variables:
muestrasDopplerSatDecidido = 0;
muestrasDopplerSat2Decidido = 0;
sateliteDecidido1 = 0;
sateliteDecidido2 = 0;
dosSatelites = false;

% Iteración de todos los satélites:
for i = 1:numeroSatelites
    % Sólo analizamos si tiene accesos:
    if istable(tablaSatATPVD{1,i}{1})
        muestrasDopplerSatDecididoAux = height(tablaSatATPVD{1,i}{1}{1,1}{1});
        % Nos quedamos con el/los satélite/s con más muestras:
        if muestrasDopplerSatDecididoAux > muestrasDopplerSatDecidido
            muestrasDopplerSat2Decidido = muestrasDopplerSatDecidido;
            sateliteDecidido2 = sateliteDecidido1;

            muestrasDopplerSatDecidido = muestrasDopplerSatDecididoAux;
            sateliteDecidido1 = i;
        elseif muestrasDopplerSatDecididoAux > muestrasDopplerSat2Decidido
            muestrasDopplerSat2Decidido = muestrasDopplerSatDecididoAux;
            sateliteDecidido2 = i;
        end
    end
end

fprintf("========================================\n");
fprintf("Se opta por analizar el satélite número %d.\n", sateliteDecidido1);

% Si existe un segundo satélite con accesos, guardamos la 
% variable dosSatelites como true:
if sateliteDecidido2 ~= 0
    dosSatelites = true;
    fprintf("Segundo satélite que se opta por analizar: %d.\n", sateliteDecidido2);
end

%% Paso 5) Doppler Shift. %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Se sigue la aproximación teórica de la siguiente página de MATLAB para
% calcular la frecuencia que recibe el satélite para cada muestreo de su
% posición:
% https://es.mathworks.com/help/satcom/ref/matlabshared.satellitescenario.satellite.dopplershift.html

% Inicialización de variables:
frecuenciaCentral = 10e9;  % 10 GHz, Frecuencia central de la señal interferente.
velocidadFuente = [0 0 0]; % [m/s], La velocidad de la fuente es nula en coordenadas ECEF, considerando ésta en tierra e inmóvil.

% Iteración de cada acceso de cada satélite:
for i = 1:numeroSatelites % Iteración sobre cada satélite
    if istable(intervalos{1,i})
    for j = 1:max(intervalos{i}.IntervalNumber(:)) % Iteración sobre el número de accesos de cada satélite

        % Cálculo de desplazamientoDoppler, frecuenciaDoppler y velocidadRelativa:
        [desplazamientoDoppler, frecuenciaDoppler, velocidadRelativa] = desplazamiento_Doppler(frecuenciaCentral, tablaSatATPVD{1,i}{1}{1,j}{1}, emisorECEF, velocidadFuente, constante);
        
        % Se representa el desplazamiento Doppler y Velocidad Relativa para la primera pasada del satélite decidido:
        if i == sateliteDecidido1 && j == 1
            doppler_Velocidad_Relativa(sateliteDecidido1, desplazamientoDoppler, velocidadRelativa, tablaSatATPVD);
        end

        % Se representa el desplazamiento Doppler y Velocidad Relativa para la primera pasada del segundo satélite decidido, si lo hay:
        if dosSatelites && i == sateliteDecidido2 && j == 1
            doppler_Velocidad_Relativa(sateliteDecidido2, desplazamientoDoppler, velocidadRelativa, tablaSatATPVD);
        end

        % En la tabla principal, se añade el desplazamiento Doppler a
        % cada muestra, de cada acceso, de cada satélite del escenario:
        tablaSatATPVD{1,i}{1}{1,j}{1} = addvars(tablaSatATPVD{1,i}{1}{1,j}{1}, desplazamientoDoppler, 'NewVariableNames', 'DesplazamientoDoppler');
    end
    end
end

%% Paso 6) Grid y FDOA, 1 Satélite y 2 Satélites. %%%%%%%%%%%%%%%%%%%%%%%%%

%--- Forma Gráfica --------------------------------------------------------
%%% Descomentar para forma gráfica %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

[modoEjecucion, estado] = grafico_Modo_Ejecucion(dosSatelites);
if not(isnumeric(estado))
    fprintf(2, estado);
    return;
end

[modoResultado, espaciadoMaximo, espaciadoMinimo, N, numeroMonteCarlo, estado] = grafico_Modo_Resultado();
if not(isnumeric(estado))
    fprintf(2, estado);
    return;
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%--------------------------------------------------------------------------

%%% Descomentar para forma manual %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% modoEjecucion = 1;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% Se representa el escenario inicial:
escenario_Inicial(modoEjecucion, imagenViaLactea, imagenTierra, constante, tablaSatTPV, sateliteDecidido1, sateliteDecidido2, tablaSatATPVD, emisorECEF);
%%
switch modoEjecucion
case 1
    %% Modo un satélite
    fprintf("========================================\n");
    fprintf("Info: Como mucho se pueden tener N = %d muestras con un sampling de %d segundo(s).\n", size(tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1},1), periodoMuestreoOrbita);
    
    %%% Descomentar para forma manual %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % Parámetros para el Grid LLA:
    % espaciadoMaximo = 15;
    % espaciadoMinimo = 15;
    % Elegir el comportamiento del sistema:
    % modoResultado = 2;
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    switch modoResultado

    case 1
        %% Realización de una ejecución, sin errores. 
        % Útil para comprobar el funcionamiento del sistema

        %%% Descomentar para forma manual %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % N = 10; % Número de muestras
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

        % Inicialización de errores en posición, velocidad y frecuencia:
        errores = [-0,0];
        errorFrecuencia = 0;
        
        if N > size(tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1},1)
            % Si se ha seleccionado una N mayor al número de muestras
            % máximo, forzar a que la N sea el número máximo:
            N = size(tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1},1);
        end

        % Selección de muestras:
        indicesAleatorios = randperm(size(tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1},1 ), N); % Se obtienen N índices aleatorios
        indicesAleatoriosOrdenados = sort(indicesAleatorios, 'ascend');
        muestras = tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1}(indicesAleatoriosOrdenados,:);

    
        % Obtener los dos puntos posibles:
        fprintf("----------------------------------------\n");
        fprintf("Satélite %d\n", sateliteDecidido1);
        [completo, ECEFPosible1, ECEFPosible2, f1, f2, conteoPunto1] = grid_FDOA(sateliteDecidido1, modoResultado, errores, errorFrecuencia, ...
            espaciadoMaximo, espaciadoMinimo, muestras, frecuenciaCentral, constante, emisorLLA, emisorECEF, tablaSatATPVD, imagenTierra, imagenViaLactea);
        
        % Resolver la indeterminación:
        [distanciaFinal1, distanciaFinal2, g1, g2, ECEFDecididoFinal, ECEFNoDecidioFinal, ECEFDecididoFinalOriginal, ECEFNoDecididoFinalOriginal, distanciaDecididaFinal] = ...
        indeterminacion(completo, ECEFPosible1, ECEFPosible2, emisorECEF, f1, f2, constante, conteoPunto1);
        
        % Se representa el resultado final:
        % Nótese que casi siempre se puede observar la separación de la superficie del punto "espejo":
        escenario_Final(modoEjecucion, imagenViaLactea, imagenTierra, constante, tablaSatTPV, sateliteDecidido1, sateliteDecidido2, tablaSatATPVD, ECEFDecididoFinal, ECEFNoDecidioFinal, emisorECEF);
        
        % Resultados:
        fprintf("========== RESULTADOS FINALES ==========\n");
        fprintf("[Punto 1 emisor estimado - Real] Distancia: %.16f metros.\n", distanciaFinal1);
        fprintf("[Punto 2 emisor estimado - Real] Distancia: %.16f metros.\n", distanciaFinal2);
        fprintf("[Punto 1 emisor estimado] Valor absoluto de g: %.16f.\n", g1);
        fprintf("[Punto 2 emisor estimado] Valor absoluto de g: %.16f.\n", g2);
        fprintf("[Final] Error en distancia: %.16f metros.\n", distanciaDecididaFinal);
    
    case 2
        %% Realización de Monte Carlo, con errores en posición y velocidad.
        % Introducción de errores en posición y velocidad del satélite.

        %%% Descomentar para forma manual %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % numeroMonteCarlo = 100;
        % N = 10; % Número de muestras
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

        % Introducción de errores en posición y velocidad del satélite.    
        % Sus elementos serán variables aleatorias uniformes comprendidas 
        % entre [0, 0; -0.2, 0.2; -0.4, 0.4; -0.6, 0.6; -0.8, 0.8; -1, 1]:
        errores = [0, 0; -0.2, 0.2; -0.4, 0.4; -0.6, 0.6; -0.8, 0.8; -1, 1];
        errorFrecuencia = 0;

        if N > size(tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1},1)
            % Si se ha seleccionado una N mayor al número de muestras
            % máximo, forzar a que la N sea el número máximo:
            N = size(tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1},1);
        end

        longitudUltima = 0;
        totalIteraciones = length(errores) * (N - 2);
        
        % Inicialización de variables usadas en Monte Carlo:
        g1MonteCarlo = zeros(numeroMonteCarlo,1);
        g2MonteCarlo = zeros(numeroMonteCarlo,1);
        ECEFDecididoFinalMonteCarlo = zeros(numeroMonteCarlo,3);
        ECEFNoDecididoFinalMonteCarlo = zeros(numeroMonteCarlo,3);
        ECEFDecididoFinalOriginalMonteCarlo = zeros(numeroMonteCarlo,3);
        ECEFNoDecididoFinalOriginalMonteCarlo = zeros(numeroMonteCarlo,3);
        distanciaDecididaFinalMonteCarlo = zeros(numeroMonteCarlo,1);

        % Inicialización de variables finales de resultados:
        distanciaDecididaFinal = zeros(length(errores), N-2);
        equivocacionAcumuladaFinal = zeros(length(errores), N-2);
        distanciaDecididaFinalRMSE = zeros(length(errores), N-2);
        numeroNaN = zeros(length(errores), N-2);
        distanciaDecididaFinalBienDecididos90 = zeros(length(errores), N-2);
        distanciaDecididaFinalRMSEBienDecididos90 = zeros(length(errores), N-2);
        
        % delete(gcp('nocreate'));
        % parpool("threads");
        % Se crea ayudaTablaSatATPVD para evitar una broadcast variable
        % cuando se utiliza parfor:
        ayudaTablaSatATPVD = tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1};
        fprintf("========================================\n");
        for e = 1:length(errores)
            % Se crea ayudaErrores para evitar una broadcast variable
            % cuando se utiliza parfor:
            ayudaErrores = errores(e,:);
            for j = 3:1:N

                % Dibujar barra por Command Window:
                longitudUltima = barra_Command_Window(e,j,N,errores,numeroMonteCarlo, longitudUltima);
                % Inicialización de equivocacionMonteCarlo:
                equivocacionMonteCarlo = false(1, numeroMonteCarlo);
                % parfor indiceMonteCarlo = 1:numeroMonteCarlo
                for indiceMonteCarlo = 1:numeroMonteCarlo

                    % Selección de muestras:
                    indicesAleatorios = randperm(size(ayudaTablaSatATPVD,1 ), j); % Se obtienen N índices aleatorios
                    indicesAleatoriosOrdenados = sort(indicesAleatorios, 'ascend');
                    muestras = ayudaTablaSatATPVD(indicesAleatoriosOrdenados,:);

                    % Obtener los dos puntos posibles:
                    [completo, ECEFPosible1, ECEFPosible2, f1, f2, conteoPunto1] = grid_FDOA(sateliteDecidido1, modoResultado, ayudaErrores, errorFrecuencia, ...
                        espaciadoMaximo, espaciadoMinimo, muestras, frecuenciaCentral, constante, emisorLLA, emisorECEF, tablaSatATPVD, imagenTierra, imagenViaLactea);
                    
                    % Resolver la indeterminación:
                    [~, ~, g1MonteCarlo(indiceMonteCarlo), g2MonteCarlo(indiceMonteCarlo), ...
                    ECEFDecididoFinalMonteCarlo(indiceMonteCarlo,:), ECEFNoDecididoFinalMonteCarlo(indiceMonteCarlo,:), ...
                    ECEFDecididoFinalOriginalMonteCarlo(indiceMonteCarlo,:), ECEFNoDecididoFinalOriginalMonteCarlo(indiceMonteCarlo,:), ...
                    distanciaDecididaFinalMonteCarlo(indiceMonteCarlo), equivocacion] = ...
                    indeterminacion(completo, ECEFPosible1, ECEFPosible2, emisorECEF, f1, f2, constante, conteoPunto1);

                    % Se guarda logical array de equivocaciones Real-Espejo:
                    equivocacionMonteCarlo(indiceMonteCarlo) = equivocacion;

                end
 
                % == Total de puntos ==
                equivocacionAcumuladaFinal(e,j-2) = sum(equivocacionMonteCarlo);
                distanciaDecididaFinal(e,j-2) = mean(distanciaDecididaFinalMonteCarlo, 'omitnan');
                distanciaDecididaFinalRMSE(e,j-2) = sqrt(mean(distanciaDecididaFinalMonteCarlo.^2, 'omitnan'));
                numeroNaN(e,j-2) = sum(isnan(distanciaDecididaFinalMonteCarlo), "All");

                % == Puntos bien decididos y Percentil 90 ==
                bienDecididos = distanciaDecididaFinalMonteCarlo(~equivocacionMonteCarlo);
                bienDecididosSinNan = bienDecididos(~isnan(bienDecididos));
                % Umbral de Percentil 90:
                umbral90 = prctile(bienDecididosSinNan,90);
                % Selección de puntos que cumplen el criterio:
                bienDecididos90 = bienDecididosSinNan(bienDecididosSinNan <= umbral90);
                distanciaDecididaFinalBienDecididos90(e,j-2) = mean(bienDecididos90);
                distanciaDecididaFinalRMSEBienDecididos90(e,j-2) = sqrt(mean(bienDecididos90.^2));

            end
        end
        fprintf('\n');
        
        modoBienDecididos = false;
        % Figura para error medio en geolocalización:
        error_Medio_Geoloc(numeroMonteCarlo, errores, distanciaDecididaFinal, modoBienDecididos);
        % Figura para RMSE en geolocalización:
        RMSE_Geoloc(numeroMonteCarlo, errores, distanciaDecididaFinalRMSE, modoBienDecididos);
        % Figura para numero de Nan (divergencias):
        numero_Divergencias(numeroMonteCarlo, errores, numeroNaN);
        % Figura para equivocaciones real-espejo:
        equivocaciones_Real_Espejo(numeroMonteCarlo, errores, equivocacionAcumuladaFinal);
        
        modoBienDecididos = true;
        % Figura para error medio en geolocalización bien decididos y Percentil 90:
        error_Medio_Geoloc(numeroMonteCarlo, errores, distanciaDecididaFinalBienDecididos90, modoBienDecididos);
        % Figura para RMSE en geolocalización bien decididos y Percentil 90:
        RMSE_Geoloc(numeroMonteCarlo, errores, distanciaDecididaFinalRMSEBienDecididos90, modoBienDecididos);

    case 3
        %% Realización de Monte Carlo, con errores en frecuencia.
        % Introducción de errores en frecuencia estimada del satélite.

        %%% Descomentar para forma manual %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % numeroMonteCarlo = 100;
        % N = 10; % Número de muestras
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

        % Sus elementos serán variables aleatorias uniformes comprendidas 
        % entre [0:2e2:frecuenciaCentral*(1/10000000)]:
        errores = [0, 0];
        errorFrecuencia = 0:2e2:frecuenciaCentral*(1/10000000);

        if N > size(tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1},1)
            % Si se ha seleccionado una N mayor al número de muestras
            % máximo, forzar a que la N sea el número máximo:
            N = size(tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1},1);
        end

        longitudUltima = 0;
        totalIteraciones = length(errores) * (N - 2);

        % Inicialización de variables usadas en Monte Carlo:
        g1MonteCarlo = zeros(numeroMonteCarlo,1);
        g2MonteCarlo = zeros(numeroMonteCarlo,1);
        ECEFDecididoFinalMonteCarlo = zeros(numeroMonteCarlo,3);
        ECEFNoDecididoFinalMonteCarlo = zeros(numeroMonteCarlo,3);
        ECEFDecididoFinalOriginalMonteCarlo = zeros(numeroMonteCarlo,3);
        ECEFNoDecididoFinalOriginalMonteCarlo = zeros(numeroMonteCarlo,3);
        distanciaDecididaFinalMonteCarlo = zeros(numeroMonteCarlo,1);

        % Inicialización de variables finales de resultados: 
        distanciaDecididaFinal = zeros(length(errorFrecuencia), N-2);
        equivocacionAcumuladaFinal = zeros(length(errorFrecuencia), N-2);
        distanciaDecididaFinalRMSE = zeros(length(errorFrecuencia), N-2);
        numeroNaN = zeros(length(errorFrecuencia), N-2);
        distanciaDecididaFinalBienDecididos90 = zeros(length(errorFrecuencia), N-2);
        distanciaDecididaFinalRMSEBienDecididos90 = zeros(length(errorFrecuencia), N-2);

        % delete(gcp('nocreate'));
        % parpool("threads");
        % Se crea ayudaTablaSatATPVD para evitar una broadcast variable
        % cuando se utiliza parfor:
        ayudaTablaSatATPVD = tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1};
        fprintf("========================================\n");
        for e = 1:length(errorFrecuencia)
            % Se crea ayudaErroresfrecuencia para evitar una broadcast 
            % variable cuando se utiliza parfor:
            ayudaErroresFrecuencia = errorFrecuencia(e);
            for j = 3:1:N
                % Dibujar barra por Command Window:
                longitudUltima = barra_Command_Window_Frecuencia(e,j,N,errorFrecuencia,numeroMonteCarlo, longitudUltima);
                % Inicialización de equivocacionMonteCarlo:
                equivocacionMonteCarlo = false(1, numeroMonteCarlo);
                
                % parfor indiceMonteCarlo = 1:numeroMonteCarlo
                for indiceMonteCarlo = 1:numeroMonteCarlo

                    % Selección de muestras:
                    indicesAleatorios = randperm(size(ayudaTablaSatATPVD,1), j); % Se obtienen N índices aleatorios
                    indicesAleatoriosOrdenados = sort(indicesAleatorios, 'ascend');
                    muestras = ayudaTablaSatATPVD(indicesAleatoriosOrdenados,:);

                    % Obtener los dos puntos posibles:
                    [completo, ECEFPosible1, ECEFPosible2, f1, f2, conteoPunto1] = grid_FDOA(sateliteDecidido1, modoResultado, errores, ayudaErroresFrecuencia, ...
                        espaciadoMaximo, espaciadoMinimo, muestras, frecuenciaCentral, constante, emisorLLA, emisorECEF, tablaSatATPVD, imagenTierra, imagenViaLactea);
                    
                    % Resolver la indeterminación:
                    [~, ~, g1MonteCarlo(indiceMonteCarlo), g2MonteCarlo(indiceMonteCarlo), ...
                    ECEFDecididoFinalMonteCarlo(indiceMonteCarlo,:), ECEFNoDecididoFinalMonteCarlo(indiceMonteCarlo,:), ...
                    ECEFDecididoFinalOriginalMonteCarlo(indiceMonteCarlo,:), ECEFNoDecididoFinalOriginalMonteCarlo(indiceMonteCarlo,:), ...
                    distanciaDecididaFinalMonteCarlo(indiceMonteCarlo), equivocacion] = ...
                    indeterminacion(completo, ECEFPosible1, ECEFPosible2, emisorECEF, f1, f2, constante, conteoPunto1);

                    % Se guarda logical array de equivocaciones Real-Espejo:
                    equivocacionMonteCarlo(indiceMonteCarlo) = equivocacion;

                end
                
                % == Total de puntos ==
                equivocacionAcumuladaFinal(e,j-2) = sum(equivocacionMonteCarlo);
                distanciaDecididaFinal(e,j-2) = mean(distanciaDecididaFinalMonteCarlo, 'omitnan');
                distanciaDecididaFinalRMSE(e,j-2) = sqrt(mean(distanciaDecididaFinalMonteCarlo.^2, 'omitnan'));
                numeroNaN(e,j-2) = sum(isnan(distanciaDecididaFinalMonteCarlo), "All");

                % == Puntos bien decididos y Percentil 90 ==
                bienDecididos = distanciaDecididaFinalMonteCarlo(~equivocacionMonteCarlo);
                bienDecididosSinNan = bienDecididos(~isnan(bienDecididos));
                % Umbral de Percentil 90:
                umbral90 = prctile(bienDecididosSinNan,90);
                % Selección de puntos que cumplen el criterio:
                bienDecididos90 = bienDecididosSinNan(bienDecididosSinNan <= umbral90);
                distanciaDecididaFinalBienDecididos90(e,j-2) = mean(bienDecididos90);
                distanciaDecididaFinalRMSEBienDecididos90(e,j-2) = sqrt(mean(bienDecididos90.^2));

            end
        end
        fprintf('\n');

        modoBienDecididos = false;
        % Figura para error medio en geolocalización:
        error_Medio_Geoloc_Frec(numeroMonteCarlo, errorFrecuencia, distanciaDecididaFinal, modoBienDecididos);
        % Figura para RMSE en geolocalización:
        RMSE_Geoloc_Frec(numeroMonteCarlo, errorFrecuencia, distanciaDecididaFinalRMSE, modoBienDecididos);
        % Figura para numero de Nan (divergencias):
        numero_Divergencias_Frecuencia(numeroMonteCarlo, errorFrecuencia, numeroNaN);
        % Figura para equivocaciones real-espejo:
        equivocaciones_Real_Espejo_Frecuencia(numeroMonteCarlo, errorFrecuencia, equivocacionAcumuladaFinal);

        modoBienDecididos = true;
        % Figura para error medio en geolocalización bien decididos y Percentil 90:
        error_Medio_Geoloc_Frec(numeroMonteCarlo, errorFrecuencia, distanciaDecididaFinalBienDecididos90, modoBienDecididos);
        % Figura para RMSE en geolocalización bien decididos y Percentil 90:
        RMSE_Geoloc_Frec(numeroMonteCarlo, errorFrecuencia, distanciaDecididaFinalRMSEBienDecididos90, modoBienDecididos);

    end
case 2
    %% Modo dos satélites
    fprintf("========================================\n");
    fprintf("Info: Como mucho se pueden tener N = %d muestras para el satélite %d y N = %d muestras para el satélite %d con un sampling de %d segundo(s).\n", ...
        size(tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1},1), sateliteDecidido1, size(tablaSatATPVD{1,sateliteDecidido2}{1}{1,1}{1},1), sateliteDecidido2, periodoMuestreoOrbita);
    
    %%% Descomentar para forma manual %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
    % Parámetros para el Grid LLA:
    % espaciadoMaximo = 15;
    % espaciadoMinimo = 15;
    % Elegir el comportamiento del sistema:
    % modoResultado = 2;
    %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

    switch modoResultado

    case 1
        %% Realización de una ejecución, sin errores. 
        % Útil para comprobar el funcionamiento del sistema

        %%% Descomentar para forma manual %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % N = 10; % Número de muestras
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        
        % Inicialización de errores en posición, velocidad y frecuencia:
        errores = [-0,0];
        errorFrecuencia = 0;

        if N > size(tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1},1) || N > size(tablaSatATPVD{1,sateliteDecidido2}{1}{1,1}{1},1)
            % Si se ha seleccionado una N mayor al número de muestras
            % máximo, se fuerza a que la N sea el número mínimo del los N máximos de los satélites:
            N = min(size(tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1},1), size(tablaSatATPVD{1,sateliteDecidido2}{1}{1,1}{1},1));
            fprintf("Info: Decremento a N = %d muestras máximas.\n", N);
        end

        % Selección de muestras primer satélite:
        indicesAleatoriosSat1 = randperm(size(tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1},1), N); % Se obtienen N índices aleatorios
        indicesAleatoriosOrdenadosSat1 = sort(indicesAleatoriosSat1, 'ascend');
        muestras1 = tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1}(indicesAleatoriosOrdenadosSat1,:);

        % Selección de muestras segundo satélite:
        indicesAleatoriosSat2 = randperm(size(tablaSatATPVD{1,sateliteDecidido2}{1}{1,1}{1},1), N); % Se obtienen N índices aleatorios
        indicesAleatoriosOrdenadosSat2 = sort(indicesAleatoriosSat2, 'ascend');
        muestras2 = tablaSatATPVD{1,sateliteDecidido2}{1}{1,1}{1}(indicesAleatoriosOrdenadosSat2,:);
    
        % Obtener los dos puntos posibles para los dos satélites:
        
        fprintf("----------------------------------------\n");
        fprintf("Satélite %d\n", sateliteDecidido1);
        [completoSat1, ECEFPosible1Sat1, ECEFPosible2Sat1, f1Sat1, f2Sat1, conteoPunto1Sat1] = grid_FDOA(sateliteDecidido1, modoResultado, errores, errorFrecuencia, ...
            espaciadoMaximo, espaciadoMinimo, muestras1, frecuenciaCentral, constante, emisorLLA, emisorECEF, tablaSatATPVD, imagenTierra, imagenViaLactea);
        fprintf("----------------------------------------\n");
        fprintf("Satélite %d\n", sateliteDecidido2);
        [completoSat2, ECEFPosible1Sat2, ECEFPosible2Sat2, f1Sat2, f2Sat2, conteoPunto1Sat2] = grid_FDOA(sateliteDecidido2, modoResultado, errores, errorFrecuencia, ...
            espaciadoMaximo, espaciadoMinimo, muestras2, frecuenciaCentral, constante, emisorLLA, emisorECEF, tablaSatATPVD, imagenTierra, imagenViaLactea);
        
        % Graficar el escenario intermedio resultante
        escenario_Intermedio_Dos_Satelites(constante, imagenViaLactea, imagenTierra, tablaSatTPV, tablaSatATPVD, ECEFPosible1Sat1, ECEFPosible2Sat1,  ECEFPosible1Sat2, ECEFPosible2Sat2, emisorECEF, sateliteDecidido1, sateliteDecidido2);
        
        % Resolver la indeterminación:
        % Nótese que casi siempre se puede observar la separación de la superficie el punto "espejo":
        [distanciaFinal1, distanciaFinal2, g1, g2, ECEFDecididoFinal, ECEFNoDecidioFinal, ECEFDecididoFinalOriginal, ECEFNoDecididoFinalOriginal, distanciaDecididaFinal] = ...
        indeterminacion_Dos_Satelites(completoSat1, ECEFPosible1Sat1, ECEFPosible2Sat1, f1Sat1, f2Sat1, conteoPunto1Sat1, completoSat2, ECEFPosible1Sat2, ECEFPosible2Sat2, f1Sat2, f2Sat2, conteoPunto1Sat2, emisorECEF, constante);
        
        % Se representa el resultado final:
        escenario_Final(modoEjecucion, imagenViaLactea, imagenTierra, constante, tablaSatTPV, sateliteDecidido1, sateliteDecidido2, tablaSatATPVD, ECEFDecididoFinal, ECEFNoDecidioFinal, emisorECEF);
        
        % Resultados:
        fprintf("===== RESULTADOS FINALES 2 SATÉLITES =====\n");
        fprintf("[Punto 1 emisor estimado - Real] Distancia: %.16f metros.\n", distanciaFinal1);
        fprintf("[Punto 2 emisor estimado - Real] Distancia: %.16f metros.\n", distanciaFinal2);
        fprintf("[Punto 1 emisor estimado] Valor absoluto de g: %.16f.\n", g1);
        fprintf("[Punto 2 emisor estimado] Valor absoluto de g: %.16f.\n", g2);
        fprintf("[Final] Error en distancia: %.16f metros.\n", distanciaDecididaFinal);
    
    case 2
        %% Realización de Monte Carlo, con errores en posición y velocidad.
        % Introducir los errores en posición y velocidad del satélite.   

        %%% Descomentar para forma manual %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % numeroMonteCarlo = 100;
        % N = 10; % Número de muestras
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

        % Sus elementos serán variables aleatorias uniformes comprendidas 
        % entre [0, 0; -0.2, 0.2; -0.4, 0.4; -0.6, 0.6; -0.8, 0.8; -1, 1]:
        errores = [0, 0; -0.2, 0.2; -0.4, 0.4; -0.6, 0.6; -0.8, 0.8; -1, 1];
        errorFrecuencia = 0;

        if N > size(tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1},1) || N > size(tablaSatATPVD{1,sateliteDecidido2}{1}{1,1}{1},1)
            % Si se ha seleccionado una N mayor al número de muestras
            % máximo, forzar a que la N sea el número mínimo del los N máximos de los satélites:
            N = min(size(tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1},1), size(tablaSatATPVD{1,sateliteDecidido2}{1}{1,1}{1},1));
            fprintf("Info: Decremento a N = %d muestras máximas.\n", N);
        end

        longitudUltima = 0;
        totalIteraciones = length(errores) * (N - 2);

        % Inicialización de variables usadas en Monte Carlo:
        g1MonteCarlo = zeros(numeroMonteCarlo,1);
        g2MonteCarlo = zeros(numeroMonteCarlo,1);
        ECEFDecididoFinalMonteCarlo = zeros(numeroMonteCarlo,3);
        ECEFNoDecididoFinalMonteCarlo = zeros(numeroMonteCarlo,3);
        ECEFDecididoFinalOriginalMonteCarlo = zeros(numeroMonteCarlo,3);
        ECEFNoDecididoFinalOriginalMonteCarlo = zeros(numeroMonteCarlo,3);
        distanciaDecididaFinalMonteCarlo = zeros(numeroMonteCarlo,1);

        % Inicialización de variables finales de resultados:
        distanciaDecididaFinal = zeros(length(errores), N-2);
        equivocacionAcumuladaFinal = zeros(length(errores), N-2);
        distanciaDecididaFinalRMSE = zeros(length(errores), N-2);
        numeroNaN = zeros(length(errores), N-2);
        distanciaDecididaFinalBienDecididos90 = zeros(length(errores), N-2);
        distanciaDecididaFinalRMSEBienDecididos90 = zeros(length(errores), N-2);

        % delete(gcp('nocreate'));
        % parpool("threads");
        % Se crea ayudaTablaSatATPVD para evitar una broadcast variable
        % cuando se utiliza parfor:
        ayudaTablaSat1ATPVD = tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1};
        ayudaTablaSat2ATPVD = tablaSatATPVD{1,sateliteDecidido2}{1}{1,1}{1};
        fprintf("========================================\n");

        for e = 1:length(errores)
            % Se crea ayudaErrores para evitar una broadcast variable
            % cuando se utiliza parfor:
            ayudaErrores = errores(e,:);
            for j = 3:1:N
                % Dibujar barra por Command Window:
                longitudUltima = barra_Command_Window(e,j,N,errores,numeroMonteCarlo, longitudUltima);
                % Inicialización de equivocacionMonteCarlo:
                equivocacionMonteCarlo = false(1, numeroMonteCarlo);
                % parfor indiceMonteCarlo = 1:numeroMonteCarlo
                for indiceMonteCarlo = 1:numeroMonteCarlo

                    % Selección de muestras satélite 1:
                    indicesAleatoriosSat1 = randperm(size(ayudaTablaSat1ATPVD,1), j); % Se obtienen N índices aleatorios
                    indicesAleatoriosOrdenadosSat1 = sort(indicesAleatoriosSat1, 'ascend');
                    muestras1 = ayudaTablaSat1ATPVD(indicesAleatoriosOrdenadosSat1,:);
            
                    % Selección de muestras satélite 2:
                    indicesAleatoriosSat2 = randperm(size(ayudaTablaSat2ATPVD,1), j); % Se obtienen N índices aleatorios
                    indicesAleatoriosOrdenadosSat2 = sort(indicesAleatoriosSat2, 'ascend');
                    muestras2 = ayudaTablaSat2ATPVD(indicesAleatoriosOrdenadosSat2,:);

                    % Obtener los dos puntos posibles para los dos satélites:
                    [completoSat1, ECEFPosible1Sat1, ECEFPosible2Sat1, f1Sat1, f2Sat1, conteoPunto1Sat1] = grid_FDOA(sateliteDecidido1, modoResultado, ayudaErrores, errorFrecuencia, ...
                        espaciadoMaximo, espaciadoMinimo, muestras1, frecuenciaCentral, constante, emisorLLA, emisorECEF, tablaSatATPVD, imagenTierra, imagenViaLactea);
                    [completoSat2, ECEFPosible1Sat2, ECEFPosible2Sat2, f1Sat2, f2Sat2, conteoPunto1Sat2] = grid_FDOA(sateliteDecidido1, modoResultado, ayudaErrores, errorFrecuencia, ...
                        espaciadoMaximo, espaciadoMinimo, muestras2, frecuenciaCentral, constante, emisorLLA, emisorECEF, tablaSatATPVD, imagenTierra, imagenViaLactea);
    
                    % Resolver la indeterminación:
                    [~, ~, g1MonteCarlo(indiceMonteCarlo), g2MonteCarlo(indiceMonteCarlo), ...
                    ECEFDecididoFinalMonteCarlo(indiceMonteCarlo,:), ECEFNoDecididoFinalMonteCarlo(indiceMonteCarlo,:), ...
                    ECEFDecididoFinalOriginalMonteCarlo(indiceMonteCarlo,:), ECEFNoDecididoFinalOriginalMonteCarlo(indiceMonteCarlo,:), ...
                    distanciaDecididaFinalMonteCarlo(indiceMonteCarlo), equivocacion] = ...
                    indeterminacion_Dos_Satelites(completoSat1, ECEFPosible1Sat1, ECEFPosible2Sat1, f1Sat1, f2Sat1, conteoPunto1Sat1, completoSat2, ...
                    ECEFPosible1Sat2, ECEFPosible2Sat2, f1Sat2, f2Sat2, conteoPunto1Sat2, emisorECEF, constante);

                    % Se guarda logical array de equivocaciones Real-Espejo:
                    equivocacionMonteCarlo(indiceMonteCarlo) = equivocacion;

                end
                
                % == Total de puntos ==
                equivocacionAcumuladaFinal(e,j-2) = sum(equivocacionMonteCarlo);
                distanciaDecididaFinal(e,j-2) = mean(distanciaDecididaFinalMonteCarlo, 'omitnan');
                distanciaDecididaFinalRMSE(e,j-2) = sqrt(mean(distanciaDecididaFinalMonteCarlo.^2, 'omitnan'));
                numeroNaN(e,j-2) = sum(isnan(distanciaDecididaFinalMonteCarlo), "All");

                % == Puntos bien decididos y Percentil 90 ==
                bienDecididos = distanciaDecididaFinalMonteCarlo(~equivocacionMonteCarlo);
                bienDecididosSinNan = bienDecididos(~isnan(bienDecididos));
                % Umbral de Percentil 90:
                umbral90 = prctile(bienDecididosSinNan,90);
                % Selección de puntos que cumplen el criterio:
                bienDecididos90 = bienDecididosSinNan(bienDecididosSinNan <= umbral90);
                distanciaDecididaFinalBienDecididos90(e,j-2) = mean(bienDecididos90);
                distanciaDecididaFinalRMSEBienDecididos90(e,j-2) = sqrt(mean(bienDecididos90.^2));

            end
        end
        fprintf('\n');
    
        modoBienDecididos = false;
        % Figura para error medio en geolocalización:
        error_Medio_Geoloc(numeroMonteCarlo, errores, distanciaDecididaFinal, modoBienDecididos);
        % Figura para RMSE en geolocalización:
        RMSE_Geoloc(numeroMonteCarlo, errores, distanciaDecididaFinalRMSE, modoBienDecididos);
        % Figura para numero de Nan (divergencias):
        numero_Divergencias(numeroMonteCarlo, errores, numeroNaN);
        % Figura para equivocaciones real-espejo:
        equivocaciones_Real_Espejo(numeroMonteCarlo, errores, equivocacionAcumuladaFinal);

        modoBienDecididos = true;
        % Figura para error medio en geolocalización bien decididos y Percentil 90:
        error_Medio_Geoloc(numeroMonteCarlo, errores, distanciaDecididaFinalBienDecididos90, modoBienDecididos);
        % Figura para RMSE en geolocalización bien decididos y Percentil 90:
        RMSE_Geoloc(numeroMonteCarlo, errores, distanciaDecididaFinalRMSEBienDecididos90, modoBienDecididos);

    case 3
        %% Realización de Monte Carlo, con errores en frecuencia.
        % Se introducen los errores en frecuencia estimada del satélite. 

        %%% Descomentar para forma manual %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        % numeroMonteCarlo = 100;
        % N = 10; % Número de muestras
        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

        % Sus elementos serán variables aleatorias uniformes comprendidas 
        % entre [0:2e2:frecuenciaCentral*(1/10000000)]:
        errores = [0, 0];
        errorFrecuencia = 0:2e2:frecuenciaCentral*(1/10000000);

        if N > size(tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1},1) || N > size(tablaSatATPVD{1,sateliteDecidido2}{1}{1,1}{1},1)
            % Si se ha seleccionado una N mayor al número de muestras
            % máximo, se fuerza a que la N sea el número mínimo del los N máximos de los satélites:
            N = min(size(tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1},1), size(tablaSatATPVD{1,sateliteDecidido2}{1}{1,1}{1},1));
            fprintf("Info: Decremento a N = %d muestras máximas.\n", N);
        end
        
        longitudUltima = 0;
        totalIteraciones = length(errores) * (N - 2);

        % Inicialización de variables usadas en Monte Carlo:
        g1MonteCarlo = zeros(numeroMonteCarlo,1);
        g2MonteCarlo = zeros(numeroMonteCarlo,1);
        ECEFDecididoFinalMonteCarlo = zeros(numeroMonteCarlo,3);
        ECEFNoDecididoFinalMonteCarlo = zeros(numeroMonteCarlo,3);
        ECEFDecididoFinalOriginalMonteCarlo = zeros(numeroMonteCarlo,3);
        ECEFNoDecididoFinalOriginalMonteCarlo = zeros(numeroMonteCarlo,3);
        distanciaDecididaFinalMonteCarlo = zeros(numeroMonteCarlo,1);

        % Inicialización de variables finales de resultados: 
        distanciaDecididaFinal = zeros(length(errorFrecuencia), N-2);
        equivocacionAcumuladaFinal = zeros(length(errorFrecuencia), N-2);
        distanciaDecididaFinalRMSE = zeros(length(errorFrecuencia), N-2);
        numeroNaN = zeros(length(errorFrecuencia), N-2);
        distanciaDecididaFinalBienDecididos90 = zeros(length(errorFrecuencia), N-2);
        distanciaDecididaFinalRMSEBienDecididos90 = zeros(length(errorFrecuencia), N-2);

        % delete(gcp('nocreate'));
        % parpool("threads");
        % Se crea ayudaTablaSatATPVD para evitar una broadcast variable
        % cuando se utiliza parfor:
        ayudaTablaSat1ATPVD = tablaSatATPVD{1,sateliteDecidido1}{1}{1,1}{1};
        ayudaTablaSat2ATPVD = tablaSatATPVD{1,sateliteDecidido2}{1}{1,1}{1};
        fprintf("========================================\n");

        for e = 1:length(errorFrecuencia)
            % Se crea ayudaErroresfrecuencia para evitar una broadcast 
            % variable cuando se utiliza parfor:
            ayudaErroresFrecuencia = errorFrecuencia(e);
            for j = 3:1:N
                % Dibujar barra por Command Window:
                longitudUltima = barra_Command_Window_Frecuencia(e,j,N,errorFrecuencia,numeroMonteCarlo, longitudUltima);
                % Inicialización de equivocacionMonteCarlo:
                equivocacionMonteCarlo = false(1, numeroMonteCarlo);

                % parfor indiceMonteCarlo = 1:numeroMonteCarlo
                for indiceMonteCarlo = 1:numeroMonteCarlo

                    % Selección de muestras satélite 1:
                    indicesAleatoriosSat1 = randperm(size(ayudaTablaSat1ATPVD,1), j); % Se obtienen N índices aleatorios
                    indicesAleatoriosOrdenadosSat1 = sort(indicesAleatoriosSat1, 'ascend');
                    muestras1 = ayudaTablaSat1ATPVD(indicesAleatoriosOrdenadosSat1,:);
            
                    % Selección de muestras satélite 2:
                    indicesAleatoriosSat2 = randperm(size(ayudaTablaSat2ATPVD,1), j); % Se obtienen N índices aleatorios
                    indicesAleatoriosOrdenadosSat2 = sort(indicesAleatoriosSat2, 'ascend');
                    muestras2 = ayudaTablaSat2ATPVD(indicesAleatoriosOrdenadosSat2,:);

                    % Obtener los dos puntos posibles para los dos satélites:
                    [completoSat1, ECEFPosible1Sat1, ECEFPosible2Sat1, f1Sat1, f2Sat1, conteoPunto1Sat1] = grid_FDOA(sateliteDecidido1, modoResultado, errores, ayudaErroresFrecuencia, ...
                        espaciadoMaximo, espaciadoMinimo, muestras1, frecuenciaCentral, constante, emisorLLA, emisorECEF, tablaSatATPVD, imagenTierra, imagenViaLactea);
                    [completoSat2, ECEFPosible1Sat2, ECEFPosible2Sat2, f1Sat2, f2Sat2, conteoPunto1Sat2] = grid_FDOA(sateliteDecidido1, modoResultado, errores, ayudaErroresFrecuencia, ...
                        espaciadoMaximo, espaciadoMinimo, muestras2, frecuenciaCentral, constante, emisorLLA, emisorECEF, tablaSatATPVD, imagenTierra, imagenViaLactea);
    
                    % Resolver la indeterminación:
                    [~, ~, g1MonteCarlo(indiceMonteCarlo), g2MonteCarlo(indiceMonteCarlo), ...
                    ECEFDecididoFinalMonteCarlo(indiceMonteCarlo,:), ECEFNoDecididoFinalMonteCarlo(indiceMonteCarlo,:), ...
                    ECEFDecididoFinalOriginalMonteCarlo(indiceMonteCarlo,:), ECEFNoDecididoFinalOriginalMonteCarlo(indiceMonteCarlo,:), ...
                    distanciaDecididaFinalMonteCarlo(indiceMonteCarlo), equivocacion] = ...
                    indeterminacion_Dos_Satelites(completoSat1, ECEFPosible1Sat1, ECEFPosible2Sat1, f1Sat1, f2Sat1, conteoPunto1Sat1, completoSat2, ...
                    ECEFPosible1Sat2, ECEFPosible2Sat2, f1Sat2, f2Sat2, conteoPunto1Sat2, emisorECEF, constante);
                    
                    % Se guarda logical array de equivocaciones Real-Espejo:
                    equivocacionMonteCarlo(indiceMonteCarlo) = equivocacion;

                end
                
                % == Total de puntos ==
                equivocacionAcumuladaFinal(e,j-2) = sum(equivocacionMonteCarlo);
                distanciaDecididaFinal(e,j-2) = mean(distanciaDecididaFinalMonteCarlo, 'omitnan');
                distanciaDecididaFinalRMSE(e,j-2) = sqrt(mean(distanciaDecididaFinalMonteCarlo.^2, 'omitnan'));
                numeroNaN(e,j-2) = sum(isnan(distanciaDecididaFinalMonteCarlo), "All");

                % == Puntos bien decididos y Percentil 90 ==
                bienDecididos = distanciaDecididaFinalMonteCarlo(~equivocacionMonteCarlo);
                bienDecididosSinNan = bienDecididos(~isnan(bienDecididos));
                % Umbral de Percentil 90:
                umbral90 = prctile(bienDecididosSinNan,90);
                % Selección de puntos que cumplen el criterio:
                bienDecididos90 = bienDecididosSinNan(bienDecididosSinNan <= umbral90);
                distanciaDecididaFinalBienDecididos90(e,j-2) = mean(bienDecididos90);
                distanciaDecididaFinalRMSEBienDecididos90(e,j-2) = sqrt(mean(bienDecididos90.^2));

            end
        end
        fprintf('\n');

        modoBienDecididos = false;
        % Figura para error medio en geolocalización:
        error_Medio_Geoloc_Frec(numeroMonteCarlo, errorFrecuencia, distanciaDecididaFinal, modoBienDecididos);
        % Figura para RMSE en geolocalización:
        RMSE_Geoloc_Frec(numeroMonteCarlo, errorFrecuencia, distanciaDecididaFinalRMSE, modoBienDecididos);
        % Figura para numero de Nan (divergencias):
        numero_Divergencias_Frecuencia(numeroMonteCarlo, errorFrecuencia, numeroNaN);
        % Figura para equivocaciones real-espejo:
        equivocaciones_Real_Espejo_Frecuencia(numeroMonteCarlo, errorFrecuencia, equivocacionAcumuladaFinal);

        modoBienDecididos = true;
        % Figura para error medio en geolocalización bien decididos y Percentil 90:
        error_Medio_Geoloc_Frec(numeroMonteCarlo, errorFrecuencia, distanciaDecididaFinalBienDecididos90, modoBienDecididos);
        % Figura para RMSE en geolocalización bien decididos y Percentil 90:
        RMSE_Geoloc_Frec(numeroMonteCarlo, errorFrecuencia, distanciaDecididaFinalRMSEBienDecididos90, modoBienDecididos);

    end
end

% Graficar las órbitas de los satélites:
orbitas_Satelites(imagenViaLactea, imagenTierra, numeroSatelites, tablaSatTPV, constante, emisorECEF, nombresSatelites);

% Animación de las órbitas de los satélites:
animacion_Orbitas(numeroSatelites, tablaSatTPV, imagenTierra, constante, emisorECEF, nombresSatelites);

fprintf("========================================\n");
fprintf("Finalización de ejecución.\n");