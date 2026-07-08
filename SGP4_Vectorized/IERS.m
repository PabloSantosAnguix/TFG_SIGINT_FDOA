%==========================================================================
%
% Función IERS:
% Gestión de los datos de tiempo y movimiento polar del IERS.
%  
%--------------------------------------------------------------------------
% Creado por:   2018/02/01   Meysam Mahooti
% Última modificación:   Pablo Santos Anguix
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - eop
%   - Mjd_UTC
%   - interp
%   - constante
% ------
% OUTPUTS:
% ------
%   - x_pole
%   - y_pole
%   - UT1_UTC
%   - LOD
%   - dpsi
%   - deps
%   - dx_pole
%   - dy_pole
%   - TAI_UTC
%
%==========================================================================

function [x_pole,y_pole,UT1_UTC,LOD,dpsi,deps,dx_pole,dy_pole,TAI_UTC] = IERS(eop, Mjd_UTC, interp, constante)
    
    if (nargin == 2)
       interp = 'n';
    end
    
    if (interp =='l')

        % Interpolación lineal:
        mjd = (floor(Mjd_UTC));
        i = find(mjd==eop(4,:),1,'first');
        preeop = eop(:,i);
        nexteop = eop(:,i+1);
        fixf = Mjd_UTC-floor(Mjd_UTC);
        % Configuración de los parámetros de rotación terrestre del IERS:
        % (UT1-UTC [s], TAI-UTC [s], x ["], y ["])
        x_pole  = preeop(5)+(nexteop(5)-preeop(5))*fixf;
        y_pole  = preeop(6)+(nexteop(6)-preeop(6))*fixf;
	    UT1_UTC = preeop(7)+(nexteop(7)-preeop(7))*fixf;
        LOD     = preeop(8)+(nexteop(8)-preeop(8))*fixf;
        dpsi    = preeop(9)+(nexteop(9)-preeop(9))*fixf;
        deps    = preeop(10)+(nexteop(10)-preeop(10))*fixf;
        dx_pole = preeop(11)+(nexteop(11)-preeop(11))*fixf;
        dy_pole = preeop(12)+(nexteop(12)-preeop(12))*fixf;
        TAI_UTC = preeop(13);
	    
        x_pole  = x_pole/constante.Arcs;  % Coordenada polar [rad]
        y_pole  = y_pole/constante.Arcs;  % Coordenada polar [rad]
        dpsi    = dpsi/constante.Arcs;
        deps    = deps/constante.Arcs;
        dx_pole = dx_pole/constante.Arcs; % Coordenada polar [rad]
        dy_pole = dy_pole/constante.Arcs; % Coordenada polar [rad]

    elseif (interp =='n')    

        mjd = (floor(Mjd_UTC));
        i = find(mjd==eop(4,:),1,'first');
        eop = eop(:,i);
        % Configuración de los parámetros de rotación terrestre del IERS:
        % (UT1-UTC [s], TAI-UTC [s], x ["], y ["])
        x_pole  = eop(5)/constante.Arcs;  % Coordenada polar [rad]
        y_pole  = eop(6)/constante.Arcs;  % Coordenada polar [rad]
	    UT1_UTC = eop(7);                 % Diferencia temporal UT1-UTC [s]
        LOD     = eop(8);                 % Duración del día [s]
        dpsi    = eop(9)/constante.Arcs;
        deps    = eop(10)/constante.Arcs;
        dx_pole = eop(11)/constante.Arcs; % Coordenada polar [rad]
        dy_pole = eop(12)/constante.Arcs; % Coordenada polar [rad]
	    TAI_UTC = eop(13);                % Diferencia temporal TAI-UTC [s]
        
    end

end