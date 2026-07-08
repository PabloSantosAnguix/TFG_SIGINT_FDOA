%==========================================================================
%
% Función teme2eci:
%
% Esta función transforma un vector desde el sistema de referencia
% TEME (True Equator Mean Equinox, ecuador verdadero y equinoccio medio)
% al sistema de referencia J2000 (Mean Equator Mean Equinox,
% ecuador medio y equinoccio medio de la época J2000).
%
% Autor:                 David Vallado           719-573-2600   30 oct 2017
% Última modificación:   Pablo Santos Anguix
%
% Inputs          Descripción                              Rango / Unidades
%   rteme       - Vector de posición de fecha                    km
%                 ecuador verdadero, equinoccio medio (TEME)   
%   vteme       - Vector de velocidad de fecha                   km/s
%                 ecuador verdadero, equinoccio medio (TEME)    
%   ateme       - Vector de aceleración de fecha                 km/s2
%                 ecuador verdadero, equinoccio medio (TEME)   
%   ttt         - Siglos julianos de tt                          Siglos
%   ddpsi       - Corrección delta psi a GCRF                    Rad
%   ddeps       - Corrección delta epsilon a GCRF                Rad
%
% Outputs:
%   reci        - Vector de posición ECI                         km
%   veci        - Vector de velocidad ECI                        km/s
%   aeci        - Vector de aceleración ECI                      km/s2
%
% Locales:
%   prec        - Matriz para ECI - MOD
%   nutteme     - Matriz para MOD - TEME
%                 aproximación para la nutación
%   eqeg        - Rotación para la ecuación de los equinoccios
%                 (solo términos geométricos)
%   tm          - Matriz combinada para TEME2ECI
%
% Acoplamiento:
%   precess     - Rotación por precesión                        ECI - MOD
%   nutation    - Rotación por nutación                         ECI - TOD
%
% Referencias:
%   Vallado       2013, 231-233
%
%==========================================================================

function [reci, veci] = teme2eci(rteme, vteme, ttt, ddpsi, ddeps, nut80)

    % [prec,psia, wa, ea, xa] = precess (ttt, '80');
    [prec, ~, ~, ~, ~] = precess (ttt, '80');

    % [deltapsi, trueeps, meaneps, omega, nut] = nutation  (ttt, ddpsi, ddeps, nut80);
    [deltapsi, ~, meaneps, ~, nut] = nutation  (ttt, ddpsi, ddeps, nut80);
    
    % Calcular eqeg:
    % Rotar TEME usando solo términos geométricos:
    eqeg = deltapsi* cos(meaneps);
    
    eqeg = rem (eqeg, 2.0*pi);
    
    eqe(1,1) =  cos(eqeg);
    eqe(1,2) =  sin(eqeg);
    eqe(1,3) =  0.0;
    eqe(2,1) = -sin(eqeg);
    eqe(2,2) =  cos(eqeg);
    eqe(2,3) =  0.0;
    eqe(3,1) =  0.0;
    eqe(3,2) =  0.0;
    eqe(3,3) =  1.0;
    
    tm = prec * nut * eqe';
    
    reci = tm * rteme;
    veci = tm * vteme;

end