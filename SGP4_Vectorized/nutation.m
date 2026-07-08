%==========================================================================
%
% Función nutation:
%
% Esta función calcula la matriz de transformación que tiene 
% en cuenta los efectos de la nutación.
%
% Autor:                 David Vallado           719-573-2600  27 jun 2002
% Última modificación:   Pablo Santos Anguix
%
% Revisiones:
%   Vallado     - Consolidar con IAU 2000                   14 feb 2005
%
% Inputs          Descripción                          Rango / Unidades
%   ttt         - Siglos julianos de tt                Siglos
%   ddpsi       - Corrección delta psi a GCRF          Rad
%   ddeps       - Corrección delta eps a GCRF          Rad
%
% Outputs:
%   deltapsi    - Ángulo de nutación                   Rad
%   trueeps     - Verdadera oblicuidad de la eclíptica Rad
%   meaneps     - Oblicuidad media de la eclíptica     Rad
%   omega       -                                      Rad
%   nut         - Matriz para TOD - MOD
%
% Locales:
%   iar80       - Enteros para FK5 1980
%   rar80       - Reales para FK5 1980
%   ttt2        - ttt al cuadrado
%   ttt3        - ttt al cubo
%   l           -                                      Rad
%   ll          -                                      Rad
%   f           -                                      Rad
%   d           -                                      Rad
%   deltaeps    - Cambio en la oblicuidad              Rad
%
% Acoplamiento:
%   fundarg     - Encontrar argumentos fundamentales
%
% Referencias:
%   Vallado       2013, 224-226
%
% [deltapsi, trueeps, meaneps, omega,nut] = nutation  (ttt, ddpsi, ddeps );
%
%==========================================================================

function [deltapsi, trueeps, meaneps, omega,nut] = nutation(ttt, ddpsi, ddeps, nut80)

    deg2rad = pi/180.0;
    
    [iar80,rar80] = iau80in(nut80);  % Coeficientes en grados
    
    % Determinar los coeficientes para la teoría de nutación IAU 1980:
    ttt2= ttt*ttt;
    ttt3= ttt2*ttt;
    
    meaneps = -46.8150 *ttt - 0.00059 *ttt2 + 0.001813 *ttt3 + 84381.448;
    meaneps = rem(meaneps/3600.0, 360.0);
    meaneps = meaneps * deg2rad;
    
    % [l, l1, f, d, omega, lonmer, lonven, lonear, lonmar, lonjup, lonsat, lonurn, lonnep, precrate] = fundarg(ttt, '80');
    [ l, l1, f, d, omega, ~, ~, ~, ~, ~, ~, ~, ~, ~] = fundarg(ttt, '80');

    %fprintf(1,'nut del arg %11.7f  %11.7f  %11.7f  %11.7f  %11.7f  \n',l*180/pi,l1*180/pi,f*180/pi,d*180/pi,omega*180/pi);
    
    deltapsi= 0.0;
    deltaeps= 0.0;
    for i= 106:-1: 1
        tempval= iar80(i,1)*l + iar80(i,2)*l1 + iar80(i,3)*f + iar80(i,4)*d + iar80(i,5)*omega;
        deltapsi= deltapsi + (rar80(i,1)+rar80(i,2)*ttt) * sin(tempval);
        deltaeps= deltaeps + (rar80(i,3)+rar80(i,4)*ttt) * cos(tempval);
    end
    
    % Calcular los parámetros de nutación:
    deltapsi = rem(deltapsi + ddpsi, 2.0 * pi);
    deltaeps = rem(deltaeps + ddeps, 2.0 * pi);
    trueeps  = meaneps + deltaeps;
    
    %fprintf(1,'meaneps %11.7f dp  %11.7f de  %11.7f te  %11.7f  ttt  %11.7f \n',meaneps*180/pi,deltapsi*180/pi,deltaeps*180/pi,trueeps*180/pi, ttt );
    
    cospsi  = cos(deltapsi);
    sinpsi  = sin(deltapsi);
    coseps  = cos(meaneps);
    sineps  = sin(meaneps);
    costrueeps = cos(trueeps);
    sintrueeps = sin(trueeps);
    
    nut(1,1) =  cospsi;
    nut(1,2) =  costrueeps * sinpsi;
    nut(1,3) =  sintrueeps * sinpsi;
    nut(2,1) = -coseps * sinpsi;
    nut(2,2) =  costrueeps * coseps * cospsi + sintrueeps * sineps;
    nut(2,3) =  sintrueeps * coseps * cospsi - sineps * costrueeps;
    nut(3,1) = -sineps * sinpsi;
    nut(3,2) =  costrueeps * sineps * cospsi - sintrueeps * coseps;
    nut(3,3) =  sintrueeps * sineps * cospsi + costrueeps * coseps;
    
    % n1 = rot1mat( trueeps );
    % n2 = rot3mat( deltapsi );
    % n3 = rot1mat( -meaneps );
    % nut = n3*n2*n1
    
end