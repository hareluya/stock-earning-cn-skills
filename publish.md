``` 
rm -Rf stock-earning-cn

mkdir stock-earning-cn

rsync -av --exclude=.git \
          --exclude=.gitignore \
          --exclude=LICENSE \
          --exclude=node_modules \
          --exclude=publish.md \
          --exclude=.env \
          --exclude=test_api.sh \
          --exclude=README.md \
git_skills/ stock-earning-cn/
```
