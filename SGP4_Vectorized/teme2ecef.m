%==========================================================================
%
%  Función teme2ecef:
%
% Esta función transforma un vector desde el sistema del ecuador verdadero 
% y equinoccio medio (True Equator Mean Equinox, TEME) a un sistema fijo 
% a la Tierra (ITRF). Los resultados tienen en cuenta los efectos del tiempo 
% sideral y del movimiento polar.
%
% Autor:                 David Vallado          719-573-2600   30 oct 2017
% Última modificación:   Pablo Santos Anguix
%
% Inputs          Descripción                          Rango / Unidades
%   rteme       - Vector posición TEME                 km
%   vteme       - Vector velociadad TEME               km/s
%   ateme       - Vector aceleración TEME              km/s2
%   ttt         - Siglos julianos de tt                Siglos
%   jdut1       - Fecha juliana de UT1                 Días desde 4713 a.c.
%   lod         - Exceso en la duración del día        Seg.
%   xp          - Coeficiente de movimiento polar      Rad
%   yp          - Coeficiente de movimiento polar      Rad
%   eqeterms    - Usar dos términos extra              0, 2
%                 (cinemáticos) después de 1997  
%
% Outputs:
%   recef       - Vector de posición fijo a la Tierra    km
%   vecef       - Vector de velocidad fijo a la Tierra   km/s
%   aecef       - Vector de aceleración fijo a la Tierra km/s2
%
% Locales:
%   st          - Matriz para PEF - TOD 
%   pm          - Matriz para ECEF - PEF
%
% Acoplamiento:
%   gstime       - Tiempo sideral medio de Greenwich   Rad
%   polarm       - Rotación por movimiento polar       PEF - ECEF
%
% Referencias:
%   Vallado       2013, 231-233
%
%==========================================================================

function [recef, vecef] = teme2ecef(rteme, vteme, ttt, jdut1, lod, xp, yp, eqeterms)

    deg2rad = pi/180.0;
    
    % Calcular el GMST (Tiempo Sideral Medio de Greenwich):
    gmst= gstime( jdut1 );
    
    % Calcular omega a partir de la teoría de la nutación
    omega=  125.04452222  + (   -6962890.5390 *ttt + ...
            7.455 *ttt*ttt + 0.008 *ttt*ttt*ttt )  / 3600.0;
    omega= rem( omega, 360.0  ) * deg2rad;
    
    % Calcular el AST medio (tiempo sideral aparente):
    % TEME no incluye aquí los términos geométricos.
    % Después de 1997, se aplican términos cinemáticos:

    if (jdut1 > 2450449.5 ) && (eqeterms > 0)
        gmstg = gmst ...
               + 0.00264*pi /(3600*180)*sin(omega) ...
               + 0.000063*pi /(3600*180)*sin(2.0 *omega);
    else
        gmstg = gmst;
    end
    
    gmstg = rem (gmstg, 2.0*pi);
    
    st(1,1) =  cos(gmstg);
    st(1,2) = -sin(gmstg);
    st(1,3) =  0.0;
    st(2,1) =  sin(gmstg);
    st(2,2) =  cos(gmstg);
    st(2,3) =  0.0;
    st(3,1) =  0.0;
    st(3,2) =  0.0;
    st(3,3) =  1.0;
    
    [pm] = polarm(xp,yp,ttt,'80');
    
    rpef  = st'*rteme;
    recef = pm'*rpef;
    
    thetasa    = 7.29211514670698e-05 * (1.0  - lod/86400.0 );
    omegaearth = [0; 0; thetasa;];
    
    vpef  = st'*vteme - cross( omegaearth,rpef );
    vecef = pm'*vpef;
    
end