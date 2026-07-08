%==========================================================================
%
% Función Mjday:
%
% Fecha Juliana Modificada a partir de la fecha y hora del calendario.
%
% Inputs:
%   Year      Componentes de la fecha del calendario
%   Month
%   Day
%   Hour      Componentes de tiempo
%   Min
%   Sec
%
% Output:
%   Mjd       Fecha Juliana Modificada
%--------------------------------------------------------------------------
% Creado por:           Meysam Mahooti        2022/09/24
% Última modificación:  Pablo Santos Anguix
%
% Referencia:
% Montenbruck O., Gill E.; Satellite Orbits: Models, Methods and 
% Applications; Springer Verlag, Heidelberg; Corrected 3rd Printing (2005).
%
%==========================================================================

function Mjd = Mjday(Year, Month, Day, Hour, Minute, Sec)

    if (nargin < 4)
        Hour   = 0;
        Minute = 0;
        Sec    = 0;
    end
    
    if (Month <= 2)
        Month = Month + 12;
        Year  = Year - 1;
    end
    
    if ((10000*Year+100*Month+Day) <= 15821004)
        b = (-2 + fix((Year+4716)/4) - 1179);        % Calendario Juliano
    else
        b = fix(Year/400)-fix(Year/100)+fix(Year/4); % Calendario Gregoriano
    end    
    
    MjdMidnight = 365*Year - 679004 + b + fix(30.6001*(Month+1)) + Day;
    FracOfDay   = (Hour+Minute/60.0+Sec/3600.0)/24.0;
    
    Mjd = MjdMidnight + FracOfDay;

end