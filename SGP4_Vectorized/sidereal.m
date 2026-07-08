%==========================================================================
%
% Función sidereal:
%
% Esta función calcula la matriz de transformación que tiene en cuenta 
% los efectos del tiempo sideral. Nótese que deltaspi no debe aplicarse 
% módulo para hacerlo positivo, ya que se multiplica en lugar de usarse 
% como argumento trigonométrico.
%
% Autor:                 David Vallado          719-573-2600    25 jun 2002
% Última modificación:   Pablo Santos Anguix
%
% Revisions
%   vallado     - fix units on kinematic terms                   5 sep 2002
%   vallado     - add terms                                     30 sep 2002
%   vallado     - consolidate with iau 2000                     14 feb 2005
%
% Inputs          Descripción                          Rango / Unidades
%   jdut1       - Siglos julianos de UT1               Días
%   deltapsi    - Ángulo de nutación                   Rad
%   meaneps     - Oblicuidad media de la eclíptica     Rad
%   omega       - Longitud del nodo ascen. de la Luna  Rad
%   lod         - Duración del día                     Seg.
%   eqeterms    - Términos para el cálculo ast         0,2
%
% Outputs:
%   st          - Matriz de transformación PEF-TOD
%   stdot       - Matriz de transformación para 
%                 PEF–TOD con tasa de variación
%
% Locales:
%   gmst        - Tiempo sideral medio de Greenwich    0 a 2pi Rad
%   ast         - GMST aparente                        0 a 2pi Rad
%   hr          - Hora                                 Hr
%   min         - Minutos                              Min
%   sec         - Segundos                             Seg.
%   temp        - Vector temporal
%   tempval     - Variable temporal
%
% Referencias:
%   Vallado       2013, 223-224
%
% [st, stdot]  = sidereal (jdut1, deltapsi, meaneps, omega, lod, eqeterms );
%
%==========================================================================

function [st,stdot]  = sidereal (jdut1, deltapsi, meaneps, omega, lod, eqeterms )
    
    % Calcular el GMST (Tiempo Sideral Medio de Greenwich):
    gmst = gstime(jdut1);
    
    % Calcular el AST medio (tiempo sideral aparente):
    % Después de 1997, se aplican términos cinemáticos además de los 
    % geométricos en la ecuación de los equinoccios:

    if (jdut1 > 2450449.5) && (eqeterms > 0)
        ast= gmst + deltapsi* cos(meaneps) ...
            + 0.00264*pi /(3600*180)*sin(omega) ...
            + 0.000063*pi /(3600*180)*sin(2.0 * omega);
    else
        ast= gmst + deltapsi* cos(meaneps);
    end
    
    ast = rem (ast, 2.0*pi);
    thetasa    = 7.29211514670698e-05 * (1.0  - lod/86400.0);
    omegaearth = thetasa;
    
    % fprintf(1,'st gmst %11.8f ast %11.8f ome  %11.8f \n', gmst*180/pi, ast*180/pi, omegaearth*180/pi );
    
    st(1,1) =  cos(ast);
    st(1,2) = -sin(ast);
    st(1,3) =  0.0;
    st(2,1) =  sin(ast);
    st(2,2) =  cos(ast);
    st(2,3) =  0.0;
    st(3,1) =  0.0;
    st(3,2) =  0.0;
    st(3,3) =  1.0;
    
    % Calcular la matriz de velocidad del tiempo sideral:
    stdot(1,1) = -omegaearth * sin(ast);
    stdot(1,2) = -omegaearth * cos(ast);
    stdot(1,3) =  0.0;
    stdot(2,1) =  omegaearth * cos(ast);
    stdot(2,2) = -omegaearth * sin(ast);
    stdot(2,3) =  0.0;
    stdot(3,1) =  0.0;
    stdot(3,2) =  0.0;
    stdot(3,3) =  0.0;

end