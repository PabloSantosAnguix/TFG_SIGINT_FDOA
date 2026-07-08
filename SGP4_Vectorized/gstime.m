%==========================================================================
%
% Función gstime:
%
% Esta función calcula el tiempo sideral de Greenwich (IAU-82).
%
% Autor:                 David Vallado            719-573-2600   7 jun 2002
% Última modificación:   Pablo Santos Anguix
%
% Inputs          Descripción                     Rango / Unidades
%   jdut1       - Fecha juliana de UT1            Días desde el 4713 a. C.
%
% Outputs:
%   gst         - Tiempo sideral de Greenwich     0 a 2pi Rad
%
% Locales:
%   temp        - Variable temporal para reales   Rad
%   tut1        - Siglos julianos desde la época
%                 del 1 de enero de 2000 a 
%                 las 12 h (UT1)
%
% Referencias:
%   Vallado       2007, 193, Eq 3-43
%
% gst = gstime(jdut1);
%
%==========================================================================

function gst = gstime(jdut1)

    twopi      = 2.0*pi;
    deg2rad    = pi/180.0;
    
    % Implementación:
    tut1= (jdut1 - 2451545.0) / 36525.0;
    
    temp = - 6.2e-6 * tut1 * tut1 * tut1 + 0.093104 * tut1 * tut1  ...
           + (876600.0 * 3600.0 + 8640184.812866) * tut1 + 67310.54841;
    
    % 360/86400 = 1/240, a grados, a radianes:
    temp = rem(temp*deg2rad/240.0,twopi);
    
    % Comprobar cuadrantes:
    if (temp < 0.0)
        temp = temp + twopi;
    end
    
    gst = temp;

end