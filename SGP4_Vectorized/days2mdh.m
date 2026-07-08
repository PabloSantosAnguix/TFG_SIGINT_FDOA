%==========================================================================
%
% Función days2mdh:
%
% Esta función convierte el día del año (días) al mes, día, hora, minuto 
% y segundo equivalentes.
%
% Autor:                 David Vallado          719-573-2600   22 jun 2002
% Última modificación:   Pablo Santos Anguix
%
% Inputs          Descripción                    Rango / Unidades
%   year        - Año                            1900 .. 2100
%   days        - Día juliano del año            1.0  .. 366.0
%
% Outputs:
%   mon         - Mes                            1 .. 12
%   day         - Día                            1 .. 28,29,30,31
%   hr          - Hora                           0 .. 23
%   minute      - Minuto                         0 .. 59
%   sec         - Segundo                        0.0 .. 59.999
%
% Locales:
%   dayofyr     - Día del año
%   temp        - Valores extendidos temporales
%   inttemp     - Valor entero temporal
%   i           - Índice
%   lmonth(12)  - Matriz de enteros que contiene el número de días por mes
%
% [mon,day,hr,minute,sec] = days2mdh (year,days)
%
%==========================================================================

function [mon,day,hr,minute,sec] = days2mdh(year,days)
    
    % Crear un array de los días de cada mes:
    lmonth = zeros(1,12);
    for i = 1:12
        lmonth(i) = 31;
        if i == 2
            lmonth(i)= 28;
        end
        if i == 4 || i == 6 || i == 9 || i == 11
            lmonth(i)= 30;
        end
    end
    
    dayofyr= floor(days);
    
    % Encuentra mes y día del mes:
    if rem(year-1900,4) == 0
        lmonth(2)= 29;
    end
    
    i= 1;
    inttemp= 0;
    while (dayofyr > inttemp + lmonth(i)) && (i < 12)
        inttemp= inttemp + lmonth(i);
        i= i+1;
    end
    
    mon= i;
    day= dayofyr - inttemp;
    
    % Encontrar horas minutos y segundos:
    temp = (days - dayofyr)*24.0;
    hr  = fix(temp);
    temp = (temp-hr) * 60.0;
    minute = fix(temp);
    sec = (temp-minute) * 60.0;

end