%==========================================================================
% 
% function modulus
% 
% Esta función calcula el módulo matemático de arg1 respecto a arg2, 
% asegurando que el resultado sea siempre no negativo.
% Es equivalente a usar mod(arg1, arg2).
%
% Inputs:
% arg1 = Número o vector
% arg2 = El módulo.
%
% Output:
% modu = arg1 mod arg2
%--------------------------------------------------------------------------
% Creado por: Meysam Mahooti
% Última modificación:   Pablo Santos Anguix
%--------------------------------------------------------------------------
% ------
% INPUTS:
% ------
%   - arg1
%   - arg2
% ------
% OUTPUTS:
% ------
%   - modu
%
%==========================================================================

function modu = modulus(arg1, arg2)

    % Calcula el residuo usando la parte entera "hacia abajo":
    modu = arg1 - floor(arg1/arg2) * arg2; 
    
    if (modu >= 0)
        % Si el resultado ya es positivo o cero, se devuelve tal cual.
        return
    else
        % Si es negativo, se le suma arg2 para que quede en el intervalo:
        % 0 <= modu < arg2
        modu = modu + arg2;
        return
    end

end