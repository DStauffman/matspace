classdef test_set_random_seed < matlab.unittest.TestCase

    % Tests the set_random_seed function with the following cases:
    %     Repeatable
    %     Different cycles
    %     Not repeatable

    properties
        old_stream,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.old_stream = RandStream.getGlobalStream();
        end
    end

    methods (TestMethodTeardown)
        function restore(self)
            RandStream.setGlobalStream(self.old_stream);
        end
    end

    methods (Test)
        function test_repeatable(self)
            matspace.utils.set_random_seed(true, [1 2 3], 3, 2);
            x = rand(1, 5);
            matspace.utils.set_random_seed(true, [1 2 3], 3, 2);
            self.verifyEqual(rand(1, 5), x);
        end

        function test_cycles(self)
            matspace.utils.set_random_seed(true, [1 1 1], 3, 1);
            x = rand(1, 5);
            matspace.utils.set_random_seed(true, [1 1 1], 3, 2);
            self.verifyNotEqual(rand(1, 5), x);
        end

        function test_not_repeatable(self)
            matspace.utils.set_random_seed(false, 0, 3, 2);
            x = rand(1, 5);
            pause(0.1);  % the seed is based on the time
            matspace.utils.set_random_seed(false, 0, 3, 2);
            self.verifyNotEqual(rand(1, 5), x);
        end
    end
end