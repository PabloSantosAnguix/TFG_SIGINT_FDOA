%==========================================================================
%
% Función Convert_Sat_State:
%
% Esta función convierte posición y velocidad satelitales desde unidades 
% Earth radii y minutos a kilómetros y kilómetros por segundo, 
% devolviendo vectores columna p y v.
%--------------------------------------------------------------------------
% Creado por:            Meysam Mahooti
% Última modificación:   Pablo Santos Anguix
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - pos
%   - vel
% ------
% OUTPUTS:
% ------
%   - p
%   - v
%
%==========================================================================

function [p, v] = Convert_Sat_State(pos, vel)
    
    % Constante del radio terrestre:
    xkmper = 6378.135;
    
    % Inicialización de los vectores de salida:
    p = zeros(3,1);
    v = zeros(3,1);
    
    % Recorre las tres componentes de pos y vel:
    for i=1:3
        p(i) = pos(i) * xkmper;
        v(i) = vel(i) * xkmper / 60;
    end
    
end