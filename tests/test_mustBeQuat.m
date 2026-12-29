classdef test_mustBeQuat < matlab.unittest.TestCase

    % Tests the mustBeQuat function with the following cases:
    %     Single and multiple quaternions
    %     Negative scalar
    %     Empty
    %     NaNs
    %     Precision
    %     Bad types, sizes and normalization
    %     Within an arguments block

    properties
        func = @matspace.quaternions.mustBeQuat;
    end

    properties (TestParameter)
        bad = struct(text='abcd', logic=true(4, 1), int=int32([0; 0; 0; 1]), imag=[0; 0; 0; 1i], row=[0 0 0 1], ...
            three=[0; 0; 1], three_dims=0.5*ones(4, 2, 2), not_norm=[0; 0; 1; 1], zero=zeros(4, 1), ...
            inf=[0; 0; 0; inf], one_of_many=[[0; 0; 0; 1], [0; 0; 0; 2]]);
    end

    methods (Test)
        function test_valid(self)
            self.verifyWarningFree(@() self.func([0; 0; 0; 1]));
            self.verifyWarningFree(@() self.func([0.5; -0.5; 0.5; 0.5]));
            self.verifyWarningFree(@() self.func(matspace.quaternions.qrot([1 2 3 1], [0.1 -2 3 0])));
        end

        function test_negative_scalar(self)
            self.verifyWarningFree(@() self.func([0.5; -0.5; 0.5; -0.5]));
        end

        function test_empty(self)
            self.verifyWarningFree(@() self.func([]));
            self.verifyWarningFree(@() self.func(zeros(4, 0)));
        end

        function test_nans(self)
            quat = [[0; 0; 0; 1], nan(4, 1)];
            self.verifyError(@() self.func(quat), 'matspace:BadQuat');
            self.verifyWarningFree(@() self.func(quat, AllowNans=true));
            self.verifyWarningFree(@() self.func(nan(4, 2), AllowNans=true));
            % only part of the quaternion is NaN
            self.verifyError(@() self.func([0; nan; 0; 1], AllowNans=true), 'matspace:BadQuat');
            % the others are still checked
            self.verifyError(@() self.func([[0; 0; 0; 2], nan(4, 1)], AllowNans=true), 'matspace:BadQuat');
        end

        function test_precision(self)
            quat = [0; 0; 0; 1 + 1e-8];
            self.verifyError(@() self.func(quat), 'matspace:BadQuat');
            self.verifyWarningFree(@() self.func(quat, Precision=1e-6));
        end

        function test_bad(self, bad)
            self.verifyError(@() self.func(bad), 'matspace:BadQuat');
        end

        function test_arguments_block(self)
            self.verifyEqual(validated([0; 0; 0; 1]), [0; 0; 0; 1]);
            self.verifyError(@() validated([0; 0; 1; 1]), 'matspace:BadQuat');
        end
    end
end

function out = validated(q)
arguments
    q (4, :) double {matspace.quaternions.mustBeQuat}
end
out = q;
end