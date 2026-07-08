%==========================================================================
%
% Función ecef2tod:
%
% Esta función transforma un vector del sistema de referencia fijo a 
% la Tierra (ITRF) al sistema de referencia de fecha verdadera (TOD).
%
% Autor:                 David Vallado          719-573-2600    4 jun 2002
% Última modificación:   Pablo Santos Anguix
%
% Inputs          Descripción                          Rango / Unidades
%   recef       - Vector posición Tierra fija          km
%   vecef       - Vector velocidad Tierra fija         km/s
%   aecef       - Vector aceleración Tierra fija       km/s2
%   ttt         - Siglos julianos de tt                Siglos
%   jdut1       - Fecha juliana de ut1                 Días desde 4713 a.c.
%   lod         - Exceso de duración del día           Segundos
%   xp          - Coeficiente de movimiento polar      Arc sec
%   yp          - Coeficiente de movimiento polar      Arc sec
%   eqeterms    - Términos para el cálculo ast         0,2
%   ddpsi       - Corrección delta psi a GCRF          Rad
%   ddeps       - Corrección delta eps a GCRF          Rad
%
% Outputs:
%   rtod        - Vector posición tod                  km
%   vtod        - Vector velocidad tod                 km/s
%   atod        - Vector aceleración tod               km/s2
%
% Locales:
%   deltapsi    - Ángulo de nutación                   Rad
%   trueeps     - Verdadera oblicuidad de la eclíptica Rad
%   meaneps     - Oblicuidad media de la eclíptica     Rad
%   omega       -                                      Rad
%   prec        - Matriz para MOD - ECI 
%   nut         - Matriz para TOD - MOD 
%   st          - Matriz para PEF - TOD 
%   stdot       - Matriz para PEF - TOD rate
%   pm          - Matriz para ECEF - PEF 
%
% Acoplamiento:
%  sidereal     - Rotación para tiempo sideral    
%  polarm       - Rotación para movimiento polar
%
% Referencias:
%  Vallado       2013, 223-231
%
% [rtod, vtod, atod] = ecef2tod(recef, vecef, aecef, ttt, jdut1, lod, xp, yp, eqeterms, ddpsi, ddeps )
%
%==========================================================================

function [rtod, vtod] = ecef2tod(recef, vecef, ttt, jdut1, lod, xp, yp, eqeterms, ddpsi, ddeps, nut80)
    
    % Buscar matrices: tener en cuenta que nut solo es necesario para 
    % las entradas del argumento st:

    % [deltapsi, trueeps, meaneps, omega, nut] = nutation(ttt, ddpsi, ddeps, nut80);
    [deltapsi, ~, meaneps, omega, ~] = nutation(ttt, ddpsi, ddeps, nut80);
    
    % [st, stdot] = sidereal(jdut1, deltapsi, meaneps, omega, lod, eqeterms);
    [st, ~] = sidereal(jdut1, deltapsi, meaneps, omega, lod, eqeterms);
    
    [pm] = polarm(xp, yp, ttt, '80');
    
    % Realizar transformaciones:
    thetasa = 7.29211514670698e-05 * (1.0  - lod/86400.0);
    omegaearth = [0; 0; thetasa;];
    
    rpef = pm*recef;
    rtod = st*rpef;
    
    vpef = pm*vecef;
    vtod = st*(vpef + cross(omegaearth,rpef));

end