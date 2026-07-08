%==========================================================================
% 
% Función timediff:
% 
% Función que calcula las diferencias de tiempo [s]
%--------------------------------------------------------------------------
% Creado por:   2018/01/27   M. Mahooti
% Última modificación:   Pablo Santos Anguix
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - UT1_UTC
%   - TAI_UTC
% ------
% OUTPUTS:
% ------
%   - UT1_TAI
%   - UTC_GPS
%   - UT1_GPS
%   - TT_UTC
%   - GPS_UTC
%
%==========================================================================

function [UT1_TAI,UTC_GPS,UT1_GPS,TT_UTC,GPS_UTC] = timediff(UT1_UTC,TAI_UTC)
    
    TT_TAI  = +32.184;          % TT-TAI  Diferencia de tiempo [s]
    
    GPS_TAI = -19.0;            % GPS-TAI Diferencia de tiempo [s]
    
    % TT_GPS  =  TT_TAI-GPS_TAI;  % TT-GPS  Diferencia de tiempo [s]
    
    % TAI_GPS = -GPS_TAI;         % TAI-GPS Diferencia de tiempo [s]
    
    UT1_TAI = UT1_UTC-TAI_UTC;  % UT1-TAI Diferencia de tiempo [s]
    
    UTC_TAI = -TAI_UTC;         % UTC-TAI Diferencia de tiempo [s]
      
    UTC_GPS = UTC_TAI-GPS_TAI;  % UTC_GPS Diferencia de tiempo [s]
    
    UT1_GPS = UT1_TAI-GPS_TAI;  % UT1-GPS Diferencia de tiempo [s]
    
    TT_UTC  = TT_TAI-UTC_TAI;   % TT-UTC  Diferencia de tiempo [s]
    
    GPS_UTC = GPS_TAI-UTC_TAI;  % GPS-UTC Diferencia de tiempo [s]

end