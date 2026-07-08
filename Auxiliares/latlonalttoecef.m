%==========================================================================
%
% Función latlonalttoecef:
%
% Función para convertir coordenadas geodésicas (Latitud, Longitud y 
% Altura) en coordenadas Earth-centered Earth-fixed (ECEF), ya sea una sola 
% coordenada (Lat1, Long1, Alt1), como 
% varias (Lat1, Long1, Alt1; Lat2, Long2, Alt2...).
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - LatLonAlt
%   - constante
% ------
% OUTPUTS:
% ------
%   - ecef
%
%==========================================================================

function ecef = latlonalttoecef(LatLonAlt, constante)

    % https://en.wikipedia.org/wiki/Geographic_coordinate_conversion#From_geodetic_to_ECEF_coordinates
    
    % Parámetros:
    Latitud = LatLonAlt(:,1);
    Longitud = LatLonAlt(:,2);
    Altitud   = LatLonAlt(:,3);

    % Excentricidad del elipsoide:
    e2 = 1 - (constante.SemiejeMenor^2 / constante.SemiejeMayor^2);

    % Radio de curvatura en el meridiano:
    N = constante.SemiejeMayor ./ sqrt(1 - e2 * (sind(Latitud)).^2);

    % Coordenadas ECEF:
    X = (N + Altitud) .* cosd(Latitud) .* cosd(Longitud);
    Y = (N + Altitud) .* cosd(Latitud) .* sind(Longitud);
    Z = (N * (1 - e2) + Altitud) .* sind(Latitud);
    
    % Se devuelven las coordenadas en ECEF:
    ecef = [X, Y, Z];

end