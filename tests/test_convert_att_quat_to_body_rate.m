classdef test_convert_att_quat_to_body_rate < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the convert_att_quat_to_body_rate function with the following cases:
    %     Nominal seconds
    %     Datetimes
    %     Durations
    %     Uneven time steps
    %     Zero rates
    %     Two quaternions
    %     No append
    %     Single quaternion
    %     Size mismatch

    methods (Static)
        function quat = propagate(init_quat, delta_angle, num_pts)
            % Builds a quaternion history by applying the same body rotation at every step
            quat = zeros(4, num_pts);
            quat(:, 1) = init_quat;
            for i = 2:num_pts
                quat(:, i) = matspace.quaternions.quat_prop(quat(:, i-1), delta_angle, true);
            end
        end
    end

    methods (Test)
        function test_nominal(self)
            delta_angle = [0.01; 0.02; -0.03];
            quat = self.propagate([0.5; 0.5; -0.5; 0.5], delta_angle, 5);
            rates = matspace.quaternions.convert_att_quat_to_body_rate(0.1 * (0:4), quat);
            self.verifyEqual(rates, repmat(10 * delta_angle, 1, 5), AbsTol=1.5e-4);
        end

        function test_datetime(self)
            delta_angle = [-0.01; 0.05; -0.03];
            quat = self.propagate([-0.5; 0.5; -0.5; 0.5], delta_angle, 12);
            time = datetime(2025, 4, 10, 13, 50, 0) + seconds(0.1 * (0:11));
            rates = matspace.quaternions.convert_att_quat_to_body_rate(time, quat);
            self.verifyEqual(rates, repmat(10 * delta_angle, 1, 12), AbsTol=5e-4);
        end

        function test_duration(self)
            quat = matspace.quaternions.qrot(3, [0, 0.6, 1.2]);
            rates = matspace.quaternions.convert_att_quat_to_body_rate(minutes(0:2), quat);
            self.verifyEqual(rates, repmat([0; 0; 0.01], 1, 3), AbsTol=1e-14);
        end

        function test_uneven_steps(self)
            quat = matspace.quaternions.qrot(2, [0, 0.1, 0.2]);
            rates = matspace.quaternions.convert_att_quat_to_body_rate([0, 1, 3], quat);
            self.verifyEqual(rates, [0 0 0; 0.1 0.05 0.05; 0 0 0], AbsTol=1e-14);
        end

        function test_zero_rates(self)
            time = 0:0.5:10;
            quat = repmat([0.5; -0.5; -0.5; 0.5], 1, length(time));
            exp = zeros(3, length(time));
            rates = matspace.quaternions.convert_att_quat_to_body_rate(time, quat);
            self.verifyEqual(rates, exp);
            time = datetime(2025, 4, 10, 13, 50, 0) + seconds(time);
            rates = matspace.quaternions.convert_att_quat_to_body_rate(time, quat);
            self.verifyEqual(rates, exp);
        end

        function test_two_quats(self)
            delta_angle = [-0.1; -0.2; -0.3];
            quat = self.propagate([0.5; -0.5; -0.5; 0.5], delta_angle, 2);
            rates = matspace.quaternions.convert_att_quat_to_body_rate([100, 110], quat);
            self.verifyEqual(rates, repmat(delta_angle / 10, 1, 2), AbsTol=1.5e-3);
        end

        function test_no_append(self)
            delta_angle = [-0.001; -0.002; -0.003];
            quat = self.propagate([0.5; -0.5; -0.5; 0.5], delta_angle, 3);
            rates = matspace.quaternions.convert_att_quat_to_body_rate([10, 10.2, 10.4], quat, Append=false);
            self.verifyEqual(rates, repmat(delta_angle / 0.2, 1, 2), AbsTol=1.5e-5);
        end

        function test_single_quat(self)
            self.verifyError(@() matspace.quaternions.convert_att_quat_to_body_rate(0, [-0.5; -0.5; -0.5; 0.5]), ...
                'matspace:quaternions:NotEnoughPoints');
        end

        function test_size_mismatch(self)
            quat = matspace.quaternions.qrot(1, [0, 0.1, 0.2]);
            self.verifyError(@() matspace.quaternions.convert_att_quat_to_body_rate([0, 1], quat), ...
                'matspace:quaternions:SizeMismatch');
        end
    end
end
