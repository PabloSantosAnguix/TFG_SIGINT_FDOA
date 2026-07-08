%==========================================================================
%
% Función jday:
%
% Esta función calcula la fecha juliana a partir del año, mes, día y la hora.
%
% Autor:                 David Vallado           719-573-2600  27 may 2002
% Última modificación:   Pablo Santos Anguix
%
% Inputs          Descripción                        Rango / Unidades
%   year        - Año                                1900 .. 2100
%   mon         - Mes                                1 .. 12
%   day         - Día                                1 .. 28,29,30,31
%   hr          - Hora de tiempo universal           0 .. 23
%   min         - Minuto de tiempo universal         0 .. 59
%   sec         - Segundo de tiempo universal        0.0 .. 59.999
%   whichtype   - Calendario juliano .o. gregoriano  'j' .o. 'g'
%
% Outputs:
%    jd          - Fecha juliana                     Días desde 4713 a.c.
%    jdfrac      - Fracción de día                   0.0 a 1.0
%                  de la fecha juliana
% Referencias:
%   Vallado       2007, 189, alg 14, ex 3-14
%
% [jd, jdfrac] = jday(yr, mon, day, hr, min, sec)
%
%==========================================================================

function [jd, jdfrac] = jday(yr, mon, day, hr, min, sec)

    % Implementación:
    jd = 367.0 * yr - floor((7 * (yr + floor((mon + 9)/12.0))) * 0.25) ...
         + floor(275 * mon/9.0) + day + 1721013.5; % Utilizar - 678987.0 para ir a mjd directamente
    jdfrac = (sec + min * 60.0 + hr *3600.0) / 86400.0;
    
    % Comprobar jdfrac:
    if jdfrac > 1.0 
        jd = jd + floor(jdfrac);
        jdfrac = jdfrac - floor(jdfrac);
    end
    
    %  - 0.5 * sign(100.0 * yr + mon - 190002.5) + 0.5;
    
end