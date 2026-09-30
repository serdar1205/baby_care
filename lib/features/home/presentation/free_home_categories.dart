/// Leading categories on the home screen that open without a subscription.
const int freeHomeCategoryCount = 4;

bool isFreeHomeCategory(int index) =>
    index >= 0 && index < freeHomeCategoryCount;
