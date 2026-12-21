function [scaled, originalNorm] = scaleVector(v, factor)
%SCALEVECTOR Multiply a vector by a scalar factor.
%   SCALED = SCALEVECTOR(V, FACTOR) multiplies every element of V by FACTOR.
%   [SCALED, ORIGINALNORM] = SCALEVECTOR(V, FACTOR) also returns the
%   Euclidean norm of the input vector.
%
%   Inputs:
%       v      - Numeric vector
%       factor - Scalar multiplier (default 1)
%
%   Outputs:
%       scaled       - The scaled vector
%       originalNorm - Euclidean norm of V before scaling
%
%   Example:
%       [s, n] = scaleVector([3 4], 2);   % s = [6 8], n = 5
%
%   See also addNumbers, norm.

if nargin < 2
    factor = 1;
end
originalNorm = norm(v);
scaled = v * factor;
end
