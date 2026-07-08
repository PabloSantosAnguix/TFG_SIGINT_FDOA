%==========================================================================
% 
% Función fmod2p:
% 
% Esta función convierte cualquier ángulo (x) en su valor equivalente 
% dentro de un ciclo de 2π.
% Ej: Si x = 7*pi -> Devuelve pi
%--------------------------------------------------------------------------
% Autor:                 Meysam Mahooti
% Última modificación:   Pablo Santos Anguix
%--------------------------------------------------------------------------
% Input:
% x = Ángulo a reducir.
%
% Output:
% x = Resultado equivalente a x de Input pero dentro de 2π.
%
%==========================================================================

function x = fmod2p(x)

    x = modulus(x,2*pi);

end