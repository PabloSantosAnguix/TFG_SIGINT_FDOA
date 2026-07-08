%==========================================================================
%
% Función desplazamiento_Doppler:
%
% Función que sirve para calcular el desplazamiento Doppler de la 
% frecuencia de la señal recibida en todas las posiciones muestreadas del 
% acceso del satélite y el emisor
%--------------------------------------------------------------------------
% Creado por Pablo Santos Anguix.
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - frecuenciaCentral
%   - tablaSatATPVD
%   - emisorECEF
%   - velocidadFuente
%   - constante
% ------
% OUTPUTS:
% ------
%   - desplazamientoDoppler
%   - frecuenciaDoppler
%   - velocidadRelativa
%
%==========================================================================

function [desplazamientoDoppler, frecuenciaDoppler, velocidadRelativa] = desplazamiento_Doppler(frecuenciaCentral, tablaSatATPVD, emisorECEF, velocidadFuente, constante)
        
        % 1) Se calcula la separación entre todas las posiciones muestreadas del acceso del satélite y el emisor:
        separacion = tablaSatATPVD.Posiciones(:,:) - emisorECEF;

        % 2) Cálculo de la norma Euclídea:
        norma = vecnorm(tablaSatATPVD.Posiciones - repmat(emisorECEF, height(tablaSatATPVD), 1), 2, 2);

        % 3) Cálculo del vector unitario de dirección:
        vectorUnitarioDir = (separacion./norma)';

        % 4) velocidadObjetivoDir será la velocidad del satélite en la dirección del vector unitario:
        velocidadObjetivoDir = dot(tablaSatATPVD.Velocidades', vectorUnitarioDir);

        % 5) velocidadFuenteDirAux será la velocidad del emisor en la dirección del vector
        % unitario. Se crea una matriz auxiliar que repetirá esa
        % velocidad el número de muestras de cada acceso, siempre será [0 0 0]:
        velocidadFuenteDirAux = repmat(velocidadFuente, height(tablaSatATPVD), 1);

        % Mismo paso que con velocidadObjetivoDir:
        velocidadFuenteDir = dot(velocidadFuenteDirAux', vectorUnitarioDir);

        % 6) La velocidad relativa entre el emisor y el satélite:
        velocidadRelativa = velocidadFuenteDir - velocidadObjetivoDir;

        % 7) La frecuencia Doppler que se obtiene en el satélite:
        frecuenciaDoppler = (constante.C - velocidadObjetivoDir)./(constante.C - velocidadFuenteDir)*frecuenciaCentral;

        % 8) El desplazamiento Doppler obtenido en el satélite:
        desplazamientoDoppler = frecuenciaDoppler(:) - frecuenciaCentral;
        
end