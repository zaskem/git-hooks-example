# git-hooks-example
Demo/Example repo illustrating the basic use of git hooks.

## Basic Concept
With git hooks various actions can be taken (scripted) in `bash`. A [number of hooks are available](https://git-scm.com/book/en/v2/Customizing-Git-Git-Hooks) and broadly fall into two categories: client-side and server-side.

With modern CI/CD practices (and typical code/repository structures) hooks are largely unnecessary and add complexity to a project, but they can be a necessary or useful tool under certain circumstances such as working within legacy constraints or taking specific action after a checkout or merge.

Hooks "live" in the `.git/hooks` directory. Samples are stubbed out automatically and the [details are well-covered in the documentation](https://git-scm.com/book/en/v2/Customizing-Git-Git-Hooks).

## Example Use Case
Let's say we have an application in which certain variables or include files need to change between environments (such as `dev` and `prod`) and we cannot accommodate this with other solutions. In this case, the `dev` environment always corresponds with the `dev` git branch, and the `prod` environment corresponds with the `prod` branch. We have two files affected by this need:
1. `app_conf.php`
2. `header.php`

Our repo contains both versions of these files (appended with `.dev` or `.prd` extensions, respectively), but importantly we _do not_ include the "destination" file in this repo. Instead, we add `app_conf.php` and `header.php` to our `.gitignore` file. This prevents either version from accidentally being added or committed back. Our repo includes these four files instead:
1. `app_conf.php.dev`
2. `app_conf.php.prd`
3. `header.php.dev`
4. `header.php.prd`

We use git hooks to check which branch we are on and copy the matching files in place. Our hooks are `post-checkout` and `post-merge` which covers our use cases (switching branches and refreshing after a `git pull` action). This gives us a hands-off way to maintain separate environment files and automate/mechanize updates/deployment, eliminating the need to manually move files. Some basic console "logging" output is added for sanity's sake since this feels a bit like magic at first.

### Assumptions
Assumptions are many for this example; for the sake of simplicity we assume the production host is _always_ using the `prod` branch and never changes. Any other host/environment is assumed to be `dev` and using the `dev` branch. Any other named branch is assumed to be a branch of `dev` or otherwise out of scope. We also assume a `git pull` is invoked on the client side at the time of deployment.

## Hook Script Function, Explained
The provided `post-checkout` and `post-merge` hooks are identical. Placed in the `.git/hooks` directory, when triggered both evaluate the trimmed output of `git branch` and using basic `bash` if/then logic write a simple output ("log") and invoke the `z_deployscripts/stageConfigFilesByEnv.sh` script with the argument for a matching environment.

## Deployment Script Function, Explained
The `z_deployscripts/stageConfigFilesByEnv.sh` script uses a `bash` array of files (`FILELIST`) and copies the `prod` or `dev` files accordingly (assuming everything non-`prod` is `dev`) and writes the output to the output stream ("log").

## Try It Yourself!
See how this works in action! Take the following steps to observe how these hook mechanisms work:

1. Clone this repo; by default you'll be on the `main` branch.
2. Copy the `post-checkout` and `post-merge` files from the `z_deployscripts` folder into the `.git/hooks` folder.
3. `git checkout dev` (or otherwise change to the `dev` branch) and notice two files appear in the `includes/` folder:
   1. `app_conf.php`
   2. `header.php`
   
   These files will be identical to their `.dev` counterparts!
4. `git checkout prod` (or otherwise change to the `prod` branch) and notice the contents of `app_conf.php` and `header.php` will now be identical to their `.prd` counterparts!
5. Switch between branches to your heart's content and watch the magic. The ignored files will change according to the current branch. Note how when you switch to the `main` branch the files do not change by design since the `main` branch does not match one of the hook patterns!