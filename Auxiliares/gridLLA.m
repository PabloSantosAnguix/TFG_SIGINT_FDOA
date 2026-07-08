%==========================================================================
%
% Función gridLLA:
%
% Esta función crea un Grid o malla con posibles puntos iniciales para
% facilitar la convergencia de Taylor. 
% Éstos puntos estarán separados entre sí por un "espaciado" en grados de
% Latitud y Longitud.
% El límite del borde del mallado será variable respecto 
% a la altura del satélite.
% Si el satélite se encuentra a baja altura, el borde del mallado estará 
% a una mayor distancia que la línea de visión del satélite, dado que si 
% el emisor se encuentra justo en el límite de visión de éste sobre la 
% tierra, podría haber problemas para converger.
% A mayor altura del satélite, menos margen se introduce en el Grid.
%
% En concreto, el límite en distancia del borde del mallado será la 
% distancia entre el valor de la muestra con menos desplazamiento Doppler 
% en Latitud y Longitud con altura 0 y de 1 a 1.5 de la distancia sobre 
% la superficie a la visual del satélite.
% alturaOrbita = norm(posicionOrbita1) - constante.SemiejeMayor;
% factor = 1 + 0.5 * exp(-alturaOrbita / 1e6);
% Para este caso, por simplicidad, se toma como radio de la Tierra
% constante (modelo esférico) su valor en el ecuador: 6378137 metros.
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - modoResultado
%   - espaciado
%   - muestras
%   - emisorLLA
%   - constante
%   - imagenTierra
%   - imagenViaLactea
% ------
% OUTPUTS:
% ------
%   - LLAFinalGrid
%   - ECEFFinalGrid
%
%==========================================================================

function [LLAFinalGrid, ECEFFinalGrid] = gridLLA(modoResultado, espaciado, muestras, emisorLLA, constante, imagenTierra, imagenViaLactea)
    
    % Se elige la posición de la órbita con menor desplazamiento Doppler,
    % ya que de este modo se estará más próximo y centrado respecto al 
    % emisor terrestre que se desea localizar:

    posicionOrbita1 = muestras.Posiciones(find(min(abs(muestras.DesplazamientoDoppler)) == abs(muestras.DesplazamientoDoppler)),:);
    LLAPosicionOrbita1 = eceftolatlonalt(posicionOrbita1, constante);
    LLAPosicionOrbita1(:,3) = 0;
    
    % Creación de los vectores de Latitud y Longitud del grid. Debe haber
    % control previo para asegurarons de que el espaciado divide los 180º
    % para Latitud y los 360º para Longitud. Además, que sean enteros.
    vectorLatitudGrid = -90:espaciado:90;
    vectorLongitudGrid = -180:espaciado:180-espaciado;
    
    % Creación de los puntos del Grid completo:
    [lat, lon] = meshgrid(vectorLatitudGrid, vectorLongitudGrid);
    LLAGrid = [lat(:) lon(:)];
    LLAGrid(:,3) = 0;
    
    % Creación del factor limitante de la distancia máxima y distancia máxima:
    alturaOrbita = norm(posicionOrbita1) - constante.SemiejeMayor;
    factor = 1 + 0.5 * exp(-alturaOrbita / 1e6);
    distanciaMaxima = factor*(constante.SemiejeMayor*acos(constante.SemiejeMayor/(norm(posicionOrbita1))));
    
    % Inicialización de LLAFinalGrid
    LLAFinalGrid = zeros(size(LLAGrid,1), 3);
    distanciaAux = zeros(size(LLAGrid,1), 1);
    
    contador = 1;
    for h = 1:size(LLAGrid,1)
        % Cálculo de la distancia entre dos puntos definidos por Latitud y
        % Longitud con la fórmula de Haversine:
        Latitud = LLAGrid(h,1);
        Longitud = LLAGrid(h,2);
        dlat = (Latitud-LLAPosicionOrbita1(1)) .* constante.Rad;  % constante.Rad = pi/180; Radianes por grado
        dlon = (Longitud-LLAPosicionOrbita1(2)) .* constante.Rad; % constante.Rad = pi/180; Radianes por grado
        Latitud1Rad = (LLAPosicionOrbita1(1)) .* constante.Rad;   % constante.Rad = pi/180; Radianes por grado
        Latitud2Rad = Latitud .* constante.Rad;                   % constante.Rad = pi/180; Radianes por grado

        distancia = 2 * constante.SemiejeMayor/1000 .* asin(sqrt((sin(dlat./2)).^2 + cos(Latitud1Rad) .* cos(Latitud2Rad) .* (sin(dlon./2)).^2)) * 1000; % Distancia en metros
       
        if distancia <= distanciaMaxima
            % Si la distancia calculada es menor que la máxima, el punto
            % pertenecerá al Grid final:
            LLAFinalGrid(contador,:) = LLAGrid(h,:);
            distanciaAux(contador) = distancia;
            contador = contador + 1;
        end
    end
    
    % Se recortan LLAFinalGrid y distanciaAux finales:
    LLAFinalGrid = LLAFinalGrid(1:contador-1, :);
    distanciaAux = distanciaAux(1:contador-1);
    
    % Ordenación de los puntos del Grid de menor a mayor distancia de la 
    % proyección sobre tierra de la muestra con menor desplazamiento Doppler:
    [~, indiceDistancia] = sort(distanciaAux);
    LLAFinalGrid = LLAFinalGrid(indiceDistancia, :);
    
    % Obtención de valores únicos del Grid:
    LLAFinalGrid = unique(LLAFinalGrid, 'rows', 'stable');
    
    % Creación del ECEF para el Grid final:
    ECEFFinalGrid = latlonalttoecef(LLAFinalGrid, constante);

    if modoResultado == 1
        % Si resultadod detallado, dibujar Grids:
        grids(LLAGrid, LLAFinalGrid, emisorLLA, LLAPosicionOrbita1, imagenViaLactea, imagenTierra, constante, ECEFFinalGrid, espaciado);
    end

end