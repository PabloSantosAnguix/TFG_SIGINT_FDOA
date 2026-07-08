%==========================================================================
%
% Función eceftolatlonalt:
%
% Función para convertir coordenadas Earth-centered Earth-fixed (ECEF)
% en coordenadas geodésicas (Latitud, Longitud y Altura), ya sea una sola 
% coordenada (x, y, z), como varias (x1, y1, z1; x2, y2, z2...)
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - ecef
%   - constante
% ------
% OUTPUTS:
% ------
%   - LatLonAlt
%
%==========================================================================

function latitudLongitudAltura = eceftolatlonalt(ecef, constante)
    
    % Inicialización de X, Y, Z:
    X = ecef(:,1);
    Y = ecef(:,2);
    Z = ecef(:,3);

    % Se guardan a, b y f:
    a = constante.SemiejeMayor;
    b = constante.SemiejeMenor;
    f = constante.Achatamiento;

    % Primera excentricidad al cuadrado:
    e2 = 1 - (1 - f)^2;
    % Segunda excentricidad al cuadrado:
    % ep2 = (a/b)^2 - 1;
    % b * (Cuadrado de la segunda excentricidad):
    bep2 = b * e2 / (1 - e2);   

    % Longitud geográfica (forma cerrada):
    longitud = atan2(Y, X);
    longitudGrados = rad2deg(longitud);

    % Latitud y altitud (método iterativo de Bowring):
    s = sqrt(X.^2 + Y.^2);
    betaAproxIni = atan2(Z, (1 - f)*s);
    
    % Estimación inicial de la latitud (en radianes):
    muAproxIni = atan2(Z + bep2 * sin(betaAproxIni).^3, s - e2 * a * cos(betaAproxIni).^3);
    
    % Ejecutar el proceso iterativo:
    mu_prev = muAproxIni;
    for iteracion = 1:5
        
        beta = atan2((1 - f) * sin(mu_prev), cos(mu_prev));
        latitud = atan2(Z + bep2 * sin(beta).^3, s - e2 * a * cos(beta).^3);
        
        % Se comprueba si se cumple la convergencia:
        if all(abs(latitud - mu_prev) < 1e-12)
            break;
        end
    
        mu_prev = latitud;
    end
    
    latitudGrados = rad2deg(latitud);
    
    % Cálculo de la altura:
    N = a ./ sqrt(1 - e2 .* sin(latitud).^2);

    altura = s .* cos(latitud) + (Z + e2.*N.*sin(latitud)).*sin(latitud) - N;

    latitudLongitudAltura = [latitudGrados longitudGrados altura];
    
end