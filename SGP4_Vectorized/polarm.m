%==========================================================================
%
% Función polarm:
%
% Esta función calcula la matriz de transformación que tiene en cuenta el 
% movimiento polar. Se manejan tanto las teorías de 1980 como las de 2000. 
% Nótese que el orden de rotación es diferente entre 1980 y 2000.
%
% Autor:                 David Vallado          719-573-2600    25 jun 2002
% Última modificación:   Pablo Santos Anguix
%
% Revisiones:
%   Vallado     - Consolidar con IAU 2000                   14 feb 2005
%
% Inputs          Descripción                              Rango / Unidades
%   xp          - Coeficiente de movimiento polar         Rad
%   yp          - Coeficiente de movimiento polar         Rad
%   ttt         - Siglos julianos de tt (Teoría 00 solo)
%   opt         - Opción de método                        '01', '02', '80'
%
% Outputs:
%   pm          - Matriz de transformación para ECEFn - PEF
%
% Locales:
%   convrt      - Conversión de arcsec a Rad
%   sp          - s prime value
%
% Referencias:
%   Vallado       2004, 207-209, 211, 223-224
%
% [pm] = polarm ( xp, yp, ttt, opt );
%
%==========================================================================

function [pm] = polarm (xp, yp, ttt, opt)
    
    cosxp = cos(xp);
    sinxp = sin(xp);
    cosyp = cos(yp);
    sinyp = sin(yp);
    
    if strcmp(opt,'80')
        pm(1,1) =  cosxp;
        pm(1,2) =  0.0;
        pm(1,3) = -sinxp;
        pm(2,1) =  sinxp * sinyp;
        pm(2,2) =  cosyp;
        pm(2,3) =  cosxp * sinyp;
        pm(3,1) =  sinxp * cosyp;
        pm(3,2) = -sinyp;
        pm(3,3) =  cosxp * cosyp;
    
        % a1 = rot2mat(xp);
        % a2 = rot1mat(yp);
        % pm = a2*a1;          
        % Matriz aproximada mediante aproximaciones de ángulo pequeño:
        %pm(1,1) =  1.0;
        %pm(2,1) =  0.0;
        %pm(3,1) =  xp;
        %pm(1,2) =  0.0;
        %pm(2,2) =  1.0;
        %pm(3,2) = -yp;
        %pm(1,3) = -xp;
        %pm(2,3) =  yp;
        %pm(3,3) =  1.0;
    else  
        convrt = pi / (3600.0*180.0);
        % Valor aproximado de sp en Radianes:
        sp = -47.0e-6 * ttt * convrt;
        cossp = cos(sp);
        sinsp = sin(sp);
    
        % Crear lka matriz:
        pm(1,1) =  cosxp * cossp;
        pm(1,2) = -cosyp * sinsp + sinyp * sinxp * cossp;
        pm(1,3) = -sinyp * sinsp - cosyp * sinxp * cossp;
        pm(2,1) =  cosxp * sinsp;
        pm(2,2) =  cosyp * cossp + sinyp * sinxp * sinsp;
        pm(2,3) =  sinyp * cossp - cosyp * sinxp * sinsp;
        pm(3,1) =  sinxp;
        pm(3,2) = -sinyp * cosxp;
        pm(3,3) =  cosyp * cosxp;
    
        % a1 = rot1mat(yp);
        % a2 = rot2mat(xp);
        % a3 = rot3mat(-sp);
        % pm = a3*a2*a1;
    end

end