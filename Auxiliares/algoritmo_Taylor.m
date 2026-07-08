%==========================================================================
%
% Función algoritmo_Taylor:
%
% Función que calcula f y F', para posterior cálculo de la delta y la 
% actualización recursiva de u, con el fin de estimar la posición 
% del emisor.
%
% Se trata probablemente de la función más importante del programa ya que
% se trata del "núcleo" de su funcionalidad. 
% Su ejecución es la más repetida, por lo que su optimización es clave 
% para evitar cuellos de botella en tiempo de ejecución (Monte Carlo).
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - u
%   - a
%   - b
%   - frecuenciaCentral
%   - constante
%   - N
%   - PosicionesMuestras
%   - VelocidadesMuestras
%   - DesplazamientoDopplerMuestras
% ------
% OUTPUTS:
% ------
%   - f
%   - FPrima
%
%==========================================================================

function [f,FPrima] = algoritmo_Taylor(u, a, b, frecuenciaCentral, constante, N, PosicionesMuestras, VelocidadesMuestras, DesplazamientoDopplerMuestras)

    % La optimización de esta función es clave para la velocidad de ejecución.
    % N = size(muestras,1);   % El número de muestras que se obtienen
    f = zeros(N+1,1);       % Inicialización de f con un valor de N muestras + 1 (Restricción WGS84).

    % 1) Se calcula la separación entre la posición muestreada del acceso del satélite y la suposición del emisor:
    separacionModelado = PosicionesMuestras - u;

    % 2) Cálculo de la norma Euclídea y cálculo del vector unitario de dirección:
    gn = sqrt(sum(separacionModelado.^2,2));
    dirUnitVectorModelado = separacionModelado ./ gn;

    % 3) VtDirModelado será la velocidad del satélite en la dirección del vector unitario:
    VtDirModelado = sum(VelocidadesMuestras .* dirUnitVectorModelado, 2);


    % 5) La frecuencia Doppler que se obtiene en el satélite menos la frecuencia central (desplazamiento Doppler):
    frecuenciaDopplerModelado = ((constante.C - VtDirModelado)./(constante.C))*frecuenciaCentral - frecuenciaCentral;

    % 6) Obtención de f(n) como la resta del desplazamiento Doppler obtenido para una ubicación "u" menos el desplazamiento Doppler de las muestras obtenidas originalmente: 
    f(1:end-1) = frecuenciaDopplerModelado - DesplazamientoDopplerMuestras;

    % 7) Cálculo de a1, a2, a3
    gn2 = gn.^2;
    gn3 = gn.^3;
    
    aux1 = ((separacionModelado(:,1)).*(separacionModelado(:,2)))./gn3;
    aux2 = ((separacionModelado(:,1)).*(separacionModelado(:,3)))./gn3;
    aux3 = ((separacionModelado(:,2)).*(separacionModelado(:,3)))./gn3;
    
    a1 = [-(gn - (separacionModelado(:,1)).^2 ./ gn)./gn2, aux1, aux2];
    a2 = [aux1, -(gn - (separacionModelado(:,2)).^2 ./ gn)./gn2, aux3];
    a3 = [aux2, aux3, -(gn - (separacionModelado(:,3)).^2 ./ gn)./gn2];

    % 9) Cálculo de las derivadas parciales de fn en F'. Se ignora la Eta del paper ya que contiene términos que no se implementan. Creación de F':
    constanteFC = (-frecuenciaCentral / constante.C);
    % Inicializamr F' con un valor de N muestras + 1 (Derivadas parciales de restricción WGS84) x 3 (du1, du2, du3).
    FPrima = constanteFC * [sum(VelocidadesMuestras .* a1, 2), sum(VelocidadesMuestras .* a2, 2), sum(VelocidadesMuestras .* a3, 2)];

    % Se termina de construir f(n) y F':
    % Es conocido que la ecuación del elipsoide WGS84 tiene la forma: 
    % x^2/a^2 + y^2/a^2 + z^2/b^2 == 1
    % Restricción de la superficie terrestre (elipsoide WGS84): WGS84 frente a sólo
    % el radio de la Tierra del paper del IEEE:
    x = u(1); y = u(2); z = u(3);
    g = (x^2)/(a^2) + (y^2)/(a^2) + (z^2)/(b^2) - 1;
    % Se añade la restricción de superficie WGS84 al final de f
    f(end) = g;
    % Se añaden las derivadas parciales de u1 u2 y u3 al final de F' (FPrima):
    FPrima(end+1,:) = [2*x/(a^2), 2*y/(a^2), 2*z/(b^2)];

end