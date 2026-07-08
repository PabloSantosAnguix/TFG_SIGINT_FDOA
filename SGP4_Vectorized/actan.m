%==========================================================================
%
% Función actan:
%
% La función usa atan2(y, x) para obtener el ángulo en (-pi,pi] y, 
% si el resultado es negativo, le suma 2*pi para desplazarlo al
% rango [0, 2*pi). Devuelve ese ángulo como t (en radianes).
%--------------------------------------------------------------------------
% Creado por:            Meysam Mahooti
% Última modificación:   Pablo Santos Anguix
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - y
%   - x
% ------
% OUTPUTS:
% ------
%   - t
%
%==========================================================================

function t = actan(y, x)

    % Obtención del ángulo entre "y" y "x":
    t = atan2(y,x);

    % Si negativo, suma 2*pi para obtenerlo en el rango [0, 2*pi):
    if (t < 0)
        t = t + 2*pi;
    end
    
end