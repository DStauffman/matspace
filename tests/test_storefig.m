classdef test_storefig < matlab.unittest.TestCase  %#ok<*PROP>

    % Tests the storefig function with the following cases:
    %     Saving one plot to disk
    %     Saving one plot to multiple plot types
    %     Saving multiple plots
    %     Bad folder location (error)
    %     Bad plot type (error)
    %     Bad characters in the name

    properties
        fig,
        ax,
        folder,
    end

    methods (TestMethodSetup)
        function initialize(self)
            self.fig = matspace.plotting.private.new_figure(Name='Figure Title', Visible='off', Theme='light');
            self.ax = axes(self.fig);
            plot(self.ax, 0:0.1:10, 4.5*sin(0:0.1:10));
            title(self.ax, 'X vs Y');
            ylim(self.ax, [-5 5]);
            folder = self.applyFixture(matlab.unittest.fixtures.TemporaryFolderFixture);
            self.folder = folder.Folder;
        end
    end

    methods (TestMethodTeardown)
        function closeFigure(self)
            close(self.fig);
        end
    end

    methods (Test)
        function test_saving(self)
            matspace.plotting.storefig(self.fig, self.folder, 'png');
            self.verifyTrue(isfile(fullfile(self.folder, 'Figure Title.png')));
        end

        function test_default_plot_type(self)
            matspace.plotting.storefig(self.fig, self.folder);
            self.verifyTrue(isfile(fullfile(self.folder, 'Figure Title.png')));
        end

        function test_multiple_plot_types(self)
            matspace.plotting.storefig(self.fig, self.folder, {'png', 'jpg'});
            self.verifyTrue(isfile(fullfile(self.folder, 'Figure Title.png')));
            self.verifyTrue(isfile(fullfile(self.folder, 'Figure Title.jpg')));
        end

        function test_multiple_figures(self)
            self.fig(2) = figure(Name='Second Title', Visible='off');
            axes(self.fig(2));
            matspace.plotting.storefig(self.fig, self.folder, 'png');
            self.verifyTrue(isfile(fullfile(self.folder, 'Figure Title.png')));
            self.verifyTrue(isfile(fullfile(self.folder, 'Second Title.png')));
        end

        function test_bad_folder(self)
            bad_folder = fullfile(self.folder, 'non_existant_path');
            self.verifyError(@() matspace.plotting.storefig(self.fig, bad_folder), 'MATLAB:validators:mustBeFolder');
        end

        function test_bad_plot_type(self)
            self.verifyError(@() matspace.plotting.storefig(self.fig, self.folder, 'bad'), 'MATLAB:validators:mustBeMember');
        end

        function test_bad_characters(self)
            self.fig.Name = 'Bad < > / names';
            matspace.plotting.storefig(self.fig, self.folder, 'png');
            if ispc
                exp = 'Bad _ _ _ names.png';
            else
                exp = 'Bad < > _ names.png';
            end
            self.verifyTrue(isfile(fullfile(self.folder, exp)));
        end
    end
end