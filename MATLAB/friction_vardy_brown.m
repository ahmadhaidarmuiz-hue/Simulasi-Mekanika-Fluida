
function [J, state] = friction_vardy_brown( ...
    velocity, state, dt, D, rho, mu, roughness, g, action)

% VARDY-BROWN TRANSIENT FRICTION MODEL
% Vítkovský 10-term exponential approximation
%
% action:
%   'initialize' : initialize memory state
%   'calculate'  : calculate friction gradient
%   'update'     : update convolution memory

M = [ ...
    5.03362, 6.4876, 10.7735, 19.904, 37.4754, ...
    70.7117, 133.46, 251.933, 476.597, 932.86];

N = [ ...
    4.78793, 51.0897, 210.868, 765.03, 2731.01, ...
    9731.44, 34668.5, 123511, 440374, 1590300];

velocity = velocity(:);

nu = mu/rho;

switch lower(action)

    case 'initialize'

        Re = mean(abs(velocity))*D/nu;

        if Re <= 2000 || Re >= 1e8
            error(['Vardy-Brown implementation requires ', ...
                '2000 < reference Reynolds < 1e8.']);
        end

        % Journal equation A15.
        % Assumption: nu_wall / nu_lam = 1.
        Astar = 0.5*sqrt(1/pi);

        kappa = log10(15.29*Re^(-0.0567));
        Bstar = Re^kappa/12.86;

        % Convert dimensionless decay rates to physical time.
        lambda = (N+Bstar)*(4*nu/D^2);

        state.memory = zeros(length(velocity),length(M));
        state.previous_velocity = velocity;
        state.M = M;
        state.lambda = lambda;
        state.Astar = Astar;
        state.Bstar = Bstar;
        state.Re_reference = Re;
        state.D = D;

        J = [];

    case 'calculate'

        if isempty(state)
            error('Vardy-Brown state belum diinisialisasi.');
        end

        if length(velocity) ~= size(state.memory,1)
            error('Ukuran array velocity tidak sesuai state.');
        end

        % 1. Quasi-steady Darcy-Weisbach component
        Jsteady = zeros(size(velocity));

        for i = 1:length(velocity)

            Re = abs(velocity(i))*D/nu;

            if Re < 1e-12
                f = 0;
            elseif Re <= 2320
                f = 64/Re;
            else
                f = 0.02;

                for k = 1:100
                    fold = f;

                    f = 1/(-2*log10( ...
                        roughness/(3.7*D) + ...
                        2.51/(Re*sqrt(f))))^2;

                    if abs(f-fold) < 1e-10
                        break;
                    end
                end
            end

            Jsteady(i) = ...
                f*velocity(i)*abs(velocity(i))/(2*g*D);

        end

        % 2. Unsteady convolution component
        integralMemory = sum( ...
            state.memory .* state.M,2);

        Junsteady = ...
            16*mu/(rho*g*D^2) * ...
            state.Astar .* integralMemory;

        % 3. Total friction gradient
        J = Jsteady + Junsteady;

    case 'update'

        if isempty(state)
            error('Vardy-Brown state belum diinisialisasi.');
        end

        if dt <= 0 || ~isfinite(dt)
            error('Time step harus positif.');
        end

        if length(velocity) ~= length(state.previous_velocity)
            error('Ukuran velocity tidak sesuai state.');
        end

        deltaV = velocity-state.previous_velocity;

        acceleration = deltaV/dt;

        lambda = state.lambda;
        x = lambda*dt;

        decay = exp(-x);

        % Stable evaluation of (1-exp(-lambda*dt))/lambda
        factor = -expm1(-x)./lambda;

        state.memory = ...
            state.memory .* decay + ...
            acceleration .* factor;

        state.previous_velocity = velocity;

        J = [];

    otherwise

        error('Action tidak dikenal.');

end

end
